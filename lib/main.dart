import 'package:flutter/material.dart';

import 'pantallas/inicio.dart';
import 'tema.dart';

void main() {
  runApp(const PermisosApp());
}

class PermisosApp extends StatelessWidget {
  const PermisosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gestión de Permisos',
      debugShowCheckedModeBanner: false,
      theme: crearTema(),
      home: const Inicio(),
    );
  }
}
