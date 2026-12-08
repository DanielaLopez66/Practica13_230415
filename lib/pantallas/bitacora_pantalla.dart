import 'package:flutter/material.dart';

import '../permisos/bitacora.dart';
import '../tema.dart';

/// Muestra cada paso del flujo de permisos: evidencia de flujo aprobado,
/// rechazado y paso por Ajustes.
class BitacoraPantalla extends StatelessWidget {
  const BitacoraPantalla({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: bitacora,
      builder: (context, _) => Pagina(
        titulo: 'Bitácora de pruebas',
        acciones: [
          if (bitacora.eventos.isNotEmpty)
            IconButton(
              tooltip: 'Limpiar',
              onPressed: bitacora.limpiar,
              icon: const Icon(Icons.delete_outline),
            ),
        ],
        children: [
          const Encabezado(
            etiqueta: 'Evidencia de pruebas',
            titulo: 'Bitácora del flujo',
            descripcion:
                'Cada paso del ciclo de vida queda registrado aquí, del más reciente '
                'al más antiguo. Útil para las capturas de flujo aprobado, rechazado y ajustes.',
          ),
          if (bitacora.eventos.isEmpty)
            Salida.texto('Todavía no hay eventos. Usa algún recurso para empezar.'),
          for (final e in bitacora.eventos) _FilaEvento(e),
        ],
      ),
    );
  }
}

class _FilaEvento extends StatelessWidget {
  const _FilaEvento(this.e);
  final Evento e;

  @override
  Widget build(BuildContext context) {
    final (icono, color) = switch (e.tipo) {
      TipoEvento.aprobado => (Icons.check_circle, Colores.verde),
      TipoEvento.rechazado => (Icons.cancel, Colores.rojo),
      TipoEvento.ajustes => (Icons.settings, Colores.naranja),
      TipoEvento.info => (Icons.info_outline, Colores.teal),
    };
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colores.tarjeta,
        border: Border.all(color: Colores.linea),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icono, color: color, size: 22),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${e.recurso} · ${e.paso}',
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(e.detalle, style: const TextStyle(color: Colores.tintaSuave)),
              ],
            ),
          ),
          Text(e.horaTexto,
              style: const TextStyle(
                  fontFamily: 'monospace', fontSize: 12, color: Colores.tintaSuave)),
        ],
      ),
    );
  }
}
