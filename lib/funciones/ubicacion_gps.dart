import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import '../permisos/bitacora.dart';
import '../permisos/gestor_permisos.dart';
import '../permisos/recursos.dart';
import '../tema.dart';
import 'comun.dart';

/// ACCESS_FINE_LOCATION + ACCESS_COARSE_LOCATION → coordenadas del reporte.
/// Alternativa: escribir la ubicación a mano.
class UbicacionGps extends StatefulWidget {
  const UbicacionGps({super.key});

  @override
  State<UbicacionGps> createState() => _UbicacionGpsState();
}

class _UbicacionGpsState extends State<UbicacionGps> {
  final manual = TextEditingController();
  Position? posicion;
  LocationAccuracyStatus? precision;
  String? textoManual;
  String? error;
  bool gpsApagado = false;
  bool cargando = false;
  bool rechazado = false;

  Future<void> obtenerUbicacion() async {
    final ok = await solicitarPermiso(context, ubicacion);
    if (!mounted) return;
    if (!ok) {
      setState(() => rechazado = true);
      return;
    }
    setState(() {
      cargando = true;
      error = null;
      gpsApagado = false;
      rechazado = false;
    });
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        setState(() {
          gpsApagado = true;
          error = 'El GPS del teléfono está apagado.';
        });
        return;
      }
      // Android 12+: el usuario pudo elegir "aproximada" en vez de "precisa"
      final p = await Geolocator.getLocationAccuracy();
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      bitacora.registrar(
        ubicacion.nombre,
        'Función',
        '${pos.latitude.toStringAsFixed(5)}, ${pos.longitude.toStringAsFixed(5)} '
            '(${p == LocationAccuracyStatus.precise ? 'FINE' : 'COARSE'})',
        TipoEvento.aprobado,
      );
      setState(() {
        posicion = pos;
        precision = p;
      });
    } catch (e) {
      // Permiso revocado a mitad de camino, tiempo agotado, etc.: sin crash
      setState(() => error = 'No se pudo obtener la ubicación. Usa la selección manual.');
      bitacora.registrar(ubicacion.nombre, 'Función', 'Error: $e', TipoEvento.rechazado);
    } finally {
      if (mounted) setState(() => cargando = false);
    }
  }

  void registrarManual() {
    final texto = manual.text.trim();
    if (texto.isEmpty) return;
    bitacora.registrar(ubicacion.nombre, 'Alternativa', 'Ubicación manual: $texto');
    setState(() => textoManual = texto);
    FocusScope.of(context).unfocus();
  }

  @override
  void dispose() {
    manual.dispose();
    super.dispose();
  }

  Widget resultado() {
    if (cargando) {
      return const Salida(
        child: Row(children: [
          SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
          SizedBox(width: 12),
          Text('Buscando señal GPS…'),
        ]),
      );
    }
    if (error != null) {
      return Salida(
        estado: Estado.mal,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(error!),
            if (gpsApagado)
              TextButton(
                onPressed: Geolocator.openLocationSettings,
                child: const Text('Encender GPS'),
              ),
          ],
        ),
      );
    }
    final pos = posicion;
    if (pos == null) return Salida.texto('Aún no hay coordenadas.');
    final precisa = precision == LocationAccuracyStatus.precise;
    return Salida(
      estado: Estado.ok,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${pos.latitude.toStringAsFixed(6)}, ${pos.longitude.toStringAsFixed(6)}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          Text('Margen de error: ±${pos.accuracy.toStringAsFixed(0)} m',
              style: const TextStyle(fontWeight: FontWeight.w400)),
          const SizedBox(height: 8),
          Pastilla(
            precisa ? 'Ubicación precisa (FINE)' : 'Ubicación aproximada (COARSE) · ~3 km',
            color: precisa ? Colores.teal : Colores.naranja,
            fondo: precisa ? Colores.tealSuave : Colores.naranjaSuave,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Pagina(
      titulo: ubicacion.nombre,
      children: [
        Encabezado(
          etiqueta: 'Recurso sensible · GPS',
          titulo: 'Ubicación del reporte',
          descripcion: ubicacion.funcion,
        ),
        const TarjetaJustificacion(ubicacion),
        Tarjeta(
          titulo: 'Coordenadas',
          icono: Icons.my_location,
          pista: 'En Android 12+ puedes elegir entre ubicación precisa o aproximada.',
          children: [
            FilledButton.icon(
              onPressed: cargando ? null : obtenerUbicacion,
              icon: const Icon(Icons.my_location),
              label: const Text('Obtener mi ubicación'),
            ),
            const SizedBox(height: 14),
            resultado(),
          ],
        ),
        TarjetaAlternativa(
          recurso: ubicacion,
          resaltar: rechazado,
          children: [
            TextField(
              controller: manual,
              decoration: const InputDecoration(
                labelText: 'Dirección o referencia',
                hintText: 'Ej. Edificio Docencia I, laboratorio 3',
              ),
              onSubmitted: (_) => registrarManual(),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: registrarManual,
              child: const Text('Usar esta ubicación'),
            ),
            if (textoManual != null) ...[
              const SizedBox(height: 10),
              Salida.texto('Ubicación registrada: $textoManual', estado: Estado.ok),
            ],
          ],
        ),
      ],
    );
  }
}
