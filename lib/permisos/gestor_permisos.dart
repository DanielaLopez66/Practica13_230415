import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../tema.dart';
import 'bitacora.dart';
import 'recursos.dart';

String nombreEstado(PermissionStatus s) => switch (s) {
      PermissionStatus.granted => 'Concedido',
      PermissionStatus.limited => 'Acceso parcial',
      PermissionStatus.denied => 'No concedido',
      PermissionStatus.permanentlyDenied => 'Bloqueado',
      PermissionStatus.restricted => 'Restringido',
      PermissionStatus.provisional => 'Provisional',
    };

/// Concedido o acceso parcial (Android 14 / iOS "fotos seleccionadas")
bool estaPermitido(PermissionStatus s) => s.isGranted || s.isLimited;

/// Ciclo de vida completo de un runtime permission:
///
///   1. Verificar estado     → consultar el permiso actual
///   2. Evaluar rationale    → detectar si ya lo rechazó antes
///   3. Diálogo educativo    → explicar el valor ANTES del diálogo del sistema
///   4. Prompt del sistema   → .request()
///   5. Manejar respuesta    → ejecutar la función o guiar a Ajustes
///
/// Devuelve true si la función puede ejecutarse. Si devuelve false, la
/// pantalla debe ofrecer la alternativa (degradación elegante), nunca
/// volver a pedir el permiso automáticamente.
Future<bool> solicitarPermiso(BuildContext context, Recurso r) async {
  // ---- PASO 1 · Verificar estado ----
  final estado = await r.permiso.status;
  bitacora.registrar(r.nombre, '1 · Verificar estado', nombreEstado(estado));

  if (estaPermitido(estado)) {
    bitacora.registrar(r.nombre, '5 · Manejar respuesta',
        'Ya estaba concedido → se ejecuta la función', TipoEvento.aprobado);
    return true;
  }
  if (!context.mounted) return false;

  if (estado.isPermanentlyDenied || estado.isRestricted) {
    gestionarRechazoPermiso(context, r);
    return false;
  }

  // ---- PASO 2 · Evaluar rationale (solo existe en Android) ----
  var rechazoPrevio = false;
  if (defaultTargetPlatform == TargetPlatform.android) {
    rechazoPrevio = await r.permiso.shouldShowRequestRationale;
  }
  bitacora.registrar(r.nombre, '2 · Evaluar rationale',
      rechazoPrevio ? 'Ya lo había rechazado antes' : 'Primera solicitud');
  if (!context.mounted) return false;

  // ---- PASO 3 · Diálogo educativo ----
  final continuar =
      await mostrarDialogoInformativo(context, r, rechazoPrevio: rechazoPrevio);
  if (!continuar) {
    bitacora.registrar(r.nombre, '3 · Diálogo educativo',
        'Eligió "Ahora no" → se ofrece: ${r.alternativa}', TipoEvento.rechazado);
    return false;
  }
  bitacora.registrar(r.nombre, '3 · Diálogo educativo', 'Eligió "Continuar"');

  // ---- PASO 4 · Prompt del sistema ----
  final resultado = await r.permiso.request();
  bitacora.registrar(
    r.nombre,
    '4 · Prompt del sistema',
    nombreEstado(resultado),
    estaPermitido(resultado) ? TipoEvento.aprobado : TipoEvento.rechazado,
  );

  // ---- PASO 5 · Manejar respuesta ----
  if (estaPermitido(resultado)) {
    bitacora.registrar(r.nombre, '5 · Manejar respuesta',
        'Se ejecuta la función', TipoEvento.aprobado);
    return true;
  }
  if (!context.mounted) return false;

  if (resultado.isPermanentlyDenied) {
    gestionarRechazoPermiso(context, r);
  } else {
    // Rechazo temporal: se podrá reintentar en la próxima acción del usuario
    bitacora.registrar(r.nombre, '5 · Manejar respuesta',
        'Rechazo temporal → ${r.alternativa}', TipoEvento.rechazado);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text('Permiso rechazado. Puedes usar: ${r.alternativa}.'),
      ));
  }
  return false;
}

/// PASO 3 · Diálogo informativo: beneficio claro, sin coerción
/// (siempre hay un botón "Ahora no").
Future<bool> mostrarDialogoInformativo(
  BuildContext context,
  Recurso r, {
  bool rechazoPrevio = false,
}) async {
  final respuesta = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: Icon(r.icono, size: 36, color: Colores.teal),
      title: Text(r.tituloDialogo),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (rechazoPrevio)
            const Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Salida(
                estado: Estado.aviso,
                child: Text(
                  'Antes rechazaste este permiso. Si vuelves a rechazarlo, '
                  'Android podría bloquearlo y tendrías que activarlo en Ajustes.',
                ),
              ),
            ),
          Text(r.mensajeDialogo),
          const SizedBox(height: 12),
          Text(
            'Si no lo permites: ${r.alternativa}.',
            style: const TextStyle(color: Colores.tintaSuave, fontSize: 13.5),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: const Text('Ahora no'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: const Text('Continuar'),
        ),
      ],
    ),
  );
  return respuesta ?? false;
}

/// Rechazo permanente: el sistema ya no muestra el diálogo, solo se puede
/// activar desde Ajustes. Se informa sin bloquear la app.
void gestionarRechazoPermiso(BuildContext context, Recurso r) {
  bitacora.registrar(r.nombre, '5 · Manejar respuesta',
      'Bloqueado → se sugiere abrir Ajustes', TipoEvento.rechazado);
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      duration: const Duration(seconds: 6),
      content: Text('Permiso de ${r.nombre} bloqueado. Habilítalo en Ajustes '
          'o usa: ${r.alternativa}.'),
      action: SnackBarAction(
        label: 'Ajustes',
        onPressed: () {
          bitacora.registrar(r.nombre, 'Ajustes', 'Abrió los ajustes de la app',
              TipoEvento.ajustes);
          openAppSettings();
        },
      ),
    ));
}
