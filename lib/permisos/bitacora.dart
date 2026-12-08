import 'package:flutter/foundation.dart';

enum TipoEvento { info, aprobado, rechazado, ajustes }

class Evento {
  Evento(this.recurso, this.paso, this.detalle, this.tipo) : hora = DateTime.now();

  final DateTime hora;
  final String recurso, paso, detalle;
  final TipoEvento tipo;

  String get horaTexto =>
      '${hora.hour.toString().padLeft(2, '0')}:'
      '${hora.minute.toString().padLeft(2, '0')}:'
      '${hora.second.toString().padLeft(2, '0')}';
}

/// Registro de cada paso del flujo de permisos.
/// Sirve como evidencia de pruebas: flujo aprobado, rechazado y ajustes.
class Bitacora extends ChangeNotifier {
  final List<Evento> eventos = [];

  void registrar(String recurso, String paso, String detalle,
      [TipoEvento tipo = TipoEvento.info]) {
    eventos.insert(0, Evento(recurso, paso, detalle, tipo));
    debugPrint('[Permisos] $recurso · $paso · $detalle');
    notifyListeners();
  }

  void limpiar() {
    eventos.clear();
    notifyListeners();
  }
}

final bitacora = Bitacora();
