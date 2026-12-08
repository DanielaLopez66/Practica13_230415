import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../permisos/bitacora.dart';
import '../permisos/gestor_permisos.dart';
import '../permisos/recursos.dart';
import '../tema.dart';
import 'comun.dart';

/// RECORD_AUDIO → dictado de observaciones. Alternativa: teclado.
class Dictado extends StatefulWidget {
  const Dictado({super.key});

  @override
  State<Dictado> createState() => _DictadoState();
}

class _DictadoState extends State<Dictado> {
  final voz = SpeechToText();
  final observaciones = TextEditingController();
  bool escuchando = false;
  bool rechazado = false;
  String? aviso;

  Future<void> alternarDictado() async {
    if (escuchando) {
      await voz.stop();
      setState(() => escuchando = false);
      return;
    }

    final ok = await solicitarPermiso(context, microfono);
    if (!mounted) return;
    if (!ok) {
      setState(() => rechazado = true);
      return;
    }

    final disponible = await voz.initialize(
      onStatus: (s) {
        if (mounted && (s == 'done' || s == 'notListening')) {
          setState(() => escuchando = false);
        }
      },
      onError: (e) {
        if (!mounted) return;
        setState(() {
          escuchando = false;
          aviso = 'No se entendió el audio (${e.errorMsg}). Intenta de nuevo o escribe.';
        });
      },
    );
    if (!mounted) return;
    if (!disponible) {
      setState(() => aviso =
          'El dictado no está disponible en este teléfono. Escribe con el teclado.');
      return;
    }

    final base = observaciones.text.trim();
    setState(() {
      escuchando = true;
      rechazado = false;
      aviso = null;
    });
    bitacora.registrar(microfono.nombre, 'Función', 'Dictado iniciado', TipoEvento.aprobado);
    await voz.listen(
      listenOptions: SpeechListenOptions(listenMode: ListenMode.dictation),
      onResult: (r) {
        final texto = r.recognizedWords;
        observaciones.text = base.isEmpty ? texto : '$base $texto';
      },
    );
  }

  @override
  void dispose() {
    voz.cancel();
    observaciones.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Pagina(
      titulo: microfono.nombre,
      children: [
        Encabezado(
          etiqueta: 'Recurso sensible · Micrófono',
          titulo: 'Dictado de observaciones',
          descripcion: microfono.funcion,
        ),
        const TarjetaJustificacion(microfono),
        Tarjeta(
          titulo: 'Observaciones del reporte',
          icono: Icons.notes,
          pista: 'Dicta con el micrófono o escribe directamente en el campo.',
          children: [
            // El campo siempre se puede editar: el teclado es la alternativa
            TextField(
              controller: observaciones,
              minLines: 4,
              maxLines: 8,
              decoration: InputDecoration(
                hintText: 'Describe lo que observaste…',
                enabledBorder: rechazado
                    ? OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Colores.naranja, width: 2),
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              style: escuchando
                  ? FilledButton.styleFrom(backgroundColor: Colores.rojo)
                  : null,
              onPressed: alternarDictado,
              icon: Icon(escuchando ? Icons.stop : Icons.mic),
              label: Text(escuchando ? 'Detener dictado' : 'Dictar con el micrófono'),
            ),
            if (escuchando) ...[
              const SizedBox(height: 12),
              const Salida(
                estado: Estado.ok,
                child: Row(children: [
                  Icon(Icons.graphic_eq, color: Colores.verde),
                  SizedBox(width: 8),
                  Text('Escuchando… habla ahora'),
                ]),
              ),
            ],
            if (rechazado) ...[
              const SizedBox(height: 12),
              Salida.texto(
                'Sin permiso de micrófono. Puedes escribir las observaciones con el teclado.',
                estado: Estado.aviso,
              ),
            ],
            if (aviso != null) ...[
              const SizedBox(height: 12),
              Salida.texto(aviso!, estado: Estado.aviso),
            ],
          ],
        ),
      ],
    );
  }
}
