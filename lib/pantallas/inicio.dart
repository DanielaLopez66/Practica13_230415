import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../funciones/agenda.dart';
import '../funciones/camara_qr.dart';
import '../funciones/dictado.dart';
import '../funciones/galeria.dart';
import '../funciones/ubicacion_gps.dart';
import '../permisos/bitacora.dart';
import '../permisos/gestor_permisos.dart';
import '../permisos/recursos.dart';
import '../tema.dart';
import 'bitacora_pantalla.dart';
import 'matriz.dart';

/// Pantalla principal. Importante: NO pide ningún permiso al abrir
/// (anti-patrón "avalancha al iniciar app"); solo consulta el estado.
class Inicio extends StatefulWidget {
  const Inicio({super.key});

  @override
  State<Inicio> createState() => _InicioState();
}

class _InicioState extends State<Inicio> with WidgetsBindingObserver {
  final Map<Recurso, PermissionStatus> estados = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    consultarEstados();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Al volver de Ajustes se vuelve a consultar: el usuario pudo revocar
  /// o conceder permisos fuera de la app (revocación externa).
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) consultarEstados(avisarCambios: true);
  }

  Future<void> consultarEstados({bool avisarCambios = false}) async {
    for (final r in recursos) {
      try {
        final nuevo = await r.permiso.status;
        final anterior = estados[r];
        if (avisarCambios && anterior != null && anterior != nuevo) {
          bitacora.registrar(r.nombre, 'Cambio externo',
              '${nombreEstado(anterior)} → ${nombreEstado(nuevo)} (desde Ajustes)',
              TipoEvento.ajustes);
        }
        estados[r] = nuevo;
      } catch (_) {
        // Plataforma sin soporte de permisos (p. ej. pruebas): se ignora
      }
    }
    if (mounted) setState(() {});
  }

  Widget pantallaDe(Recurso r) => switch (r) {
        camara => const CamaraQr(),
        ubicacion => const UbicacionGps(),
        microfono => const Dictado(),
        multimedia => const Galeria(),
        _ => const Agenda(),
      };

  Future<void> abrir(Widget pantalla) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => pantalla));
    consultarEstados();
  }

  @override
  Widget build(BuildContext context) {
    return Pagina(
      titulo: 'Gestión de Permisos',
      acciones: [
        IconButton(
          tooltip: 'Matriz de permisos',
          onPressed: () => abrir(const Matriz()),
          icon: const Icon(Icons.table_chart_outlined),
        ),
        IconButton(
          tooltip: 'Bitácora de pruebas',
          onPressed: () => abrir(const BitacoraPantalla()),
          icon: const Icon(Icons.history),
        ),
      ],
      children: [
        const Encabezado(
          etiqueta: 'Desarrollo Móvil Integral · Semana 13',
          titulo: 'Gestión y Políticas de Permisos Móviles',
          descripcion:
              'Cada recurso sensible se pide solo cuando lo usas, explicando para qué '
              'sirve, y siempre hay una alternativa si lo rechazas.',
        ),
        const _CicloDeVida(),
        const Padding(
          padding: EdgeInsets.fromLTRB(2, 8, 0, 10),
          child: Text('Recursos sensibles',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w700)),
        ),
        for (final r in recursos)
          _TarjetaRecurso(
            recurso: r,
            estado: estados[r],
            onTap: () => abrir(pantallaDe(r)),
          ),
        const SizedBox(height: 8),
        Tarjeta(
          titulo: 'Ajustes de la app',
          icono: Icons.settings,
          pista: 'Puedes conceder o revocar cualquier permiso en cualquier momento. '
              'Al volver, la app detecta el cambio y sigue funcionando.',
          children: [
            OutlinedButton.icon(
              onPressed: () {
                bitacora.registrar('App', 'Ajustes', 'Abrió los ajustes de la app',
                    TipoEvento.ajustes);
                openAppSettings();
              },
              icon: const Icon(Icons.open_in_new),
              label: const Text('Abrir Ajustes'),
            ),
          ],
        ),
      ],
    );
  }
}

class _CicloDeVida extends StatelessWidget {
  const _CicloDeVida();

  static const pasos = [
    ('Verificar estado', 'Consultar permiso actual'),
    ('Evaluar rationale', 'Detectar rechazo previo'),
    ('Diálogo educativo', 'Explicar valor al usuario'),
    ('Prompt sistema', 'Lanzar solicitud nativa'),
    ('Manejar respuesta', 'Ejecutar o guiar a ajustes'),
  ];

  @override
  Widget build(BuildContext context) {
    return Tarjeta(
      titulo: 'Ciclo de vida de un runtime permission',
      icono: Icons.loop,
      children: [
        for (var i = 0; i < pasos.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 13,
                  backgroundColor: i == 2 ? Colores.naranja : Colores.teal,
                  child: Text('${i + 1}',
                      style: const TextStyle(
                          color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text.rich(TextSpan(children: [
                    TextSpan(
                        text: '${pasos[i].$1}  ',
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    TextSpan(
                        text: pasos[i].$2,
                        style: const TextStyle(color: Colores.tintaSuave)),
                  ])),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _TarjetaRecurso extends StatelessWidget {
  const _TarjetaRecurso({required this.recurso, required this.estado, required this.onTap});

  final Recurso recurso;
  final PermissionStatus? estado;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = estado;
    final (color, fondo) = switch (s) {
      PermissionStatus.granted => (Colores.verde, Colores.verdeSuave),
      PermissionStatus.limited => (Colores.teal, Colores.tealSuave),
      PermissionStatus.permanentlyDenied ||
      PermissionStatus.restricted =>
        (Colores.rojo, Colores.rojoSuave),
      _ => (Colores.tintaSuave, Colores.fondo2),
    };

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colores.tarjeta,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: Colores.linea),
          borderRadius: BorderRadius.circular(14),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: Colores.tealSuave,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(recurso.icono, color: Colores.teal),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(recurso.nombre,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(recurso.funcion,
                          style: const TextStyle(color: Colores.tintaSuave, fontSize: 13.5)),
                      const SizedBox(height: 8),
                      Pastilla(s == null ? 'Consultando…' : nombreEstado(s),
                          color: color, fondo: fondo),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colores.tintaSuave),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
