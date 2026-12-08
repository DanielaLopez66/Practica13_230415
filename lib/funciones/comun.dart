import 'package:flutter/material.dart';

import '../permisos/recursos.dart';
import '../tema.dart';

/// Tarjeta "¿Por qué se pide?": permiso, tipo y justificación funcional.
class TarjetaJustificacion extends StatelessWidget {
  const TarjetaJustificacion(this.recurso, {super.key});
  final Recurso recurso;

  @override
  Widget build(BuildContext context) {
    return Tarjeta(
      titulo: '¿Por qué se pide este permiso?',
      icono: Icons.verified_user_outlined,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Pastilla(recurso.permisoAndroid,
                color: Colores.tinta, fondo: Colores.fondo2),
            const Pastilla('Peligroso (runtime)',
                color: Colores.naranja, fondo: Colores.naranjaSuave),
          ],
        ),
        const SizedBox(height: 12),
        Text('Justificación: ${recurso.justificacion}.'),
        const SizedBox(height: 4),
        const Text(
          'Se solicita solo al pulsar el botón (momento justo), nunca al abrir la app.',
          style: TextStyle(color: Colores.tintaSuave, fontSize: 13.5),
        ),
      ],
    );
  }
}

/// Tarjeta de la alternativa sin permiso (degradación elegante).
/// Siempre está disponible; se resalta cuando el permiso fue rechazado.
class TarjetaAlternativa extends StatelessWidget {
  const TarjetaAlternativa({
    super.key,
    required this.recurso,
    required this.resaltar,
    required this.children,
  });

  final Recurso recurso;
  final bool resaltar;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Tarjeta(
      titulo: 'Alternativa: ${recurso.alternativa}',
      icono: Icons.alt_route,
      colorBorde: resaltar ? Colores.naranja : null,
      pista: resaltar
          ? 'No diste el permiso, pero puedes seguir usando la app así.'
          : 'Funciona aunque no concedas el permiso.',
      children: children,
    );
  }
}
