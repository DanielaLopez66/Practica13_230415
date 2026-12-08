import 'package:flutter/material.dart';

import '../permisos/recursos.dart';
import '../tema.dart';

/// Matriz de Permisos: permiso, tipo, justificación funcional y plan ante rechazo.
class Matriz extends StatelessWidget {
  const Matriz({super.key});

  @override
  Widget build(BuildContext context) {
    final filas = [
      for (final r in recursos)
        (r.permisoAndroid, true, r.justificacion, r.alternativa),
      // INTERNET es normal: se concede al instalar y no se pide en ejecución
      ('INTERNET', false, 'Sincronización con API Cloud y dictado en línea',
          'Modo Offline-First local'),
    ];

    return Pagina(
      titulo: 'Matriz de permisos',
      children: [
        const Encabezado(
          etiqueta: 'Documentación técnica',
          titulo: 'Matriz de Permisos',
          descripcion:
              'Cada permiso declarado en AndroidManifest.xml tiene una justificación '
              'funcional y un plan alternativo si el usuario lo rechaza.',
        ),
        Container(
          decoration: BoxDecoration(
            color: Colores.tarjeta,
            border: Border.all(color: Colores.linea),
            borderRadius: BorderRadius.circular(14),
          ),
          clipBehavior: Clip.antiAlias,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              headingRowColor: const WidgetStatePropertyAll(Colores.tinta),
              headingTextStyle:
                  const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
              dataRowMaxHeight: 64,
              columns: const [
                DataColumn(label: Text('Permiso')),
                DataColumn(label: Text('Tipo')),
                DataColumn(label: Text('Justificación funcional')),
                DataColumn(label: Text('Plan ante rechazo')),
              ],
              rows: [
                for (final (permiso, peligroso, justificacion, plan) in filas)
                  DataRow(cells: [
                    DataCell(ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 190),
                      child: Text(permiso,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                    )),
                    DataCell(Text(
                      peligroso ? 'Peligroso' : 'Normal',
                      style: TextStyle(
                        color: peligroso ? Colores.naranja : Colores.teal,
                        fontWeight: FontWeight.w600,
                      ),
                    )),
                    DataCell(Text(justificacion)),
                    DataCell(Text(plan)),
                  ]),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Tarjeta(
          titulo: 'Normales vs. peligrosos',
          icono: Icons.shield_outlined,
          children: [
            Text('• Normales: bajo impacto en privacidad, se otorgan automáticamente '
                'al instalar y el usuario no los revoca (INTERNET).'),
            SizedBox(height: 6),
            Text('• Peligrosos (runtime): acceden a datos sensibles, requieren '
                'aprobación manual en ejecución y se pueden revocar en cualquier '
                'momento (CAMERA, LOCATION, RECORD_AUDIO, READ_MEDIA_IMAGES, '
                'READ_CONTACTS).'),
          ],
        ),
        const Tarjeta(
          titulo: 'Anti-patrones evitados',
          icono: Icons.block,
          colorBorde: Colores.naranja,
          children: [
            Text('✓ Sin avalancha al iniciar: no se pide nada al abrir la app.'),
            SizedBox(height: 4),
            Text('✓ Sin bucle infinito: tras un rechazo no se vuelve a pedir solo.'),
            SizedBox(height: 4),
            Text('✓ Sin permisos huérfanos: cada permiso del manifiesto tiene función.'),
            SizedBox(height: 4),
            Text('✓ Sin crash: los errores por permisos revocados se capturan.'),
          ],
        ),
      ],
    );
  }
}
