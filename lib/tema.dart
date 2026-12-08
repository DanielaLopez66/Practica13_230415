import 'package:flutter/material.dart';

/// Colores de la práctica (los mismos de la presentación de la semana 13)
class Colores {
  static const fondo = Color(0xFFF8FAFC);
  static const fondo2 = Color(0xFFF1F5F9);
  static const tarjeta = Colors.white;
  static const tinta = Color(0xFF0F172A);
  static const tintaSuave = Color(0xFF475569);
  static const linea = Color(0xFFE2E8F0);
  static const teal = Color(0xFF0F766E);
  static const tealSuave = Color(0xFFE6F4F1);
  static const naranja = Color(0xFFEA580C);
  static const naranjaSuave = Color(0xFFFFF1E8);
  static const verde = Color(0xFF15803D);
  static const verdeSuave = Color(0xFFE7F6EC);
  static const rojo = Color(0xFFB91C1C);
  static const rojoSuave = Color(0xFFFDECEC);
}

ThemeData crearTema() {
  final redondeado = RoundedRectangleBorder(borderRadius: BorderRadius.circular(10));
  const relleno = EdgeInsets.symmetric(horizontal: 18, vertical: 14);
  final borde = OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: const BorderSide(color: Colores.linea),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Colores.teal,
      primary: Colores.teal,
      secondary: Colores.naranja,
      surface: Colores.tarjeta,
    ),
    scaffoldBackgroundColor: Colores.fondo,
    appBarTheme: const AppBarTheme(
      backgroundColor: Colores.tinta,
      foregroundColor: Colors.white,
      elevation: 0,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(shape: redondeado, padding: relleno),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: redondeado,
        padding: relleno,
        foregroundColor: Colores.tinta,
        side: const BorderSide(color: Colores.linea),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colores.tarjeta,
      isDense: true,
      border: borde,
      enabledBorder: borde,
      focusedBorder: borde.copyWith(
        borderSide: const BorderSide(color: Colores.teal, width: 2),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Colores.tarjeta,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
    ),
    snackBarTheme: const SnackBarThemeData(behavior: SnackBarBehavior.floating),
  );
}

// ---------------------------------------------------------------------------
// Piezas visuales reutilizables
// ---------------------------------------------------------------------------

/// Estructura de cada pantalla: barra superior y contenido centrado con scroll.
class Pagina extends StatelessWidget {
  const Pagina({super.key, required this.titulo, required this.children, this.acciones});

  final String titulo;
  final List<Widget> children;
  final List<Widget>? acciones;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(titulo), actions: acciones),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 48),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Etiqueta pequeña en mayúsculas + título grande + descripción.
class Encabezado extends StatelessWidget {
  const Encabezado({
    super.key,
    required this.etiqueta,
    required this.titulo,
    required this.descripcion,
  });

  final String etiqueta, titulo, descripcion;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            etiqueta.toUpperCase(),
            style: const TextStyle(
              color: Colores.naranja,
              fontWeight: FontWeight.w700,
              fontSize: 12.5,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            titulo,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: Colores.tinta,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            descripcion,
            style: const TextStyle(color: Colores.tintaSuave, fontSize: 15.5, height: 1.45),
          ),
        ],
      ),
    );
  }
}

/// Tarjeta blanca con borde.
class Tarjeta extends StatelessWidget {
  const Tarjeta({
    super.key,
    this.titulo,
    this.icono,
    this.pista,
    this.colorBorde,
    required this.children,
  });

  final String? titulo;
  final IconData? icono;
  final String? pista;
  final Color? colorBorde;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colores.tarjeta,
        border: Border.all(
          color: colorBorde ?? Colores.linea,
          width: colorBorde == null ? 1 : 2,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (titulo != null)
            Row(
              children: [
                if (icono != null) ...[
                  Icon(icono, color: colorBorde ?? Colores.teal, size: 22),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    titulo!,
                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          if (pista != null) ...[
            const SizedBox(height: 4),
            Text(pista!, style: const TextStyle(color: Colores.tintaSuave, fontSize: 14)),
          ],
          if (titulo != null || pista != null) const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}

enum Estado { normal, ok, mal, aviso }

/// Caja de resultado con color según el estado.
class Salida extends StatelessWidget {
  const Salida({super.key, required this.child, this.estado = Estado.normal});

  Salida.texto(String texto, {super.key, this.estado = Estado.normal})
      : child = Text(texto);

  final Widget child;
  final Estado estado;

  @override
  Widget build(BuildContext context) {
    final (fondo, borde, tinta) = switch (estado) {
      Estado.normal => (Colores.fondo2, Colores.linea, Colores.tinta),
      Estado.ok => (Colores.verdeSuave, const Color(0xFFB7E2C4), Colores.verde),
      Estado.mal => (Colores.rojoSuave, const Color(0xFFF5C2C2), Colores.rojo),
      Estado.aviso => (Colores.naranjaSuave, const Color(0xFFFCD3B6), Colores.naranja),
    };
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: fondo,
        border: Border.all(color: borde),
        borderRadius: BorderRadius.circular(10),
      ),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: tinta, fontSize: 15, fontWeight: FontWeight.w500),
        child: child,
      ),
    );
  }
}

/// Pastilla pequeña de color (para tipo de permiso y estado).
class Pastilla extends StatelessWidget {
  const Pastilla(this.texto, {super.key, required this.color, required this.fondo});

  final String texto;
  final Color color, fondo;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: fondo, borderRadius: BorderRadius.circular(99)),
      child: Text(
        texto,
        style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12),
      ),
    );
  }
}
