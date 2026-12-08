import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:practica_flutter/main.dart';
import 'package:practica_flutter/permisos/gestor_permisos.dart';
import 'package:practica_flutter/permisos/recursos.dart';

void main() {
  test('cada recurso tiene justificación y plan ante rechazo', () {
    expect(recursos, hasLength(5));
    for (final r in recursos) {
      expect(r.justificacion, isNotEmpty);
      expect(r.alternativa, isNotEmpty);
      expect(r.mensajeDialogo, isNotEmpty);
    }
  });

  test('estados de permiso', () {
    expect(estaPermitido(PermissionStatus.granted), isTrue);
    expect(estaPermitido(PermissionStatus.limited), isTrue);
    expect(estaPermitido(PermissionStatus.denied), isFalse);
    expect(estaPermitido(PermissionStatus.permanentlyDenied), isFalse);
    expect(nombreEstado(PermissionStatus.permanentlyDenied), 'Bloqueado');
  });

  testWidgets('inicio lista los 5 recursos sin pedir permisos', (tester) async {
    await tester.pumpWidget(const PermisosApp());
    await tester.pump();
    for (final r in recursos) {
      expect(find.text(r.nombre), findsOneWidget);
    }
  });

  testWidgets('diálogo informativo: "Ahora no" devuelve false', (tester) async {
    late bool resultado;
    await tester.pumpWidget(MaterialApp(
      home: Builder(
        builder: (context) => TextButton(
          onPressed: () async =>
              resultado = await mostrarDialogoInformativo(context, camara),
          child: const Text('abrir'),
        ),
      ),
    ));
    await tester.tap(find.text('abrir'));
    await tester.pumpAndSettle();
    expect(find.text('Acceso a Cámara Requerido'), findsOneWidget);
    await tester.tap(find.text('Ahora no'));
    await tester.pumpAndSettle();
    expect(resultado, isFalse);
  });

  testWidgets('la matriz muestra INTERNET como permiso normal', (tester) async {
    await tester.pumpWidget(const PermisosApp());
    await tester.tap(find.byTooltip('Matriz de permisos'));
    await tester.pumpAndSettle();
    expect(find.text('INTERNET'), findsOneWidget);
    expect(find.text('Normal'), findsOneWidget);
    expect(find.text('Peligroso'), findsNWidgets(5));
  });
}
