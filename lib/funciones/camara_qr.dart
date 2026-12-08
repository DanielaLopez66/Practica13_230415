import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../permisos/bitacora.dart';
import '../permisos/gestor_permisos.dart';
import '../permisos/recursos.dart';
import '../tema.dart';
import 'comun.dart';

/// CAMERA → escaneo de códigos QR. Alternativa: ingreso manual de folio.
class CamaraQr extends StatefulWidget {
  const CamaraQr({super.key});

  @override
  State<CamaraQr> createState() => _CamaraQrState();
}

class _CamaraQrState extends State<CamaraQr> {
  final folioManual = TextEditingController();
  String? folio;
  String origen = '';
  bool rechazado = false;

  Future<void> abrirEscanerQR() async {
    final ok = await solicitarPermiso(context, camara);
    if (!mounted) return;
    if (!ok) {
      setState(() => rechazado = true);
      return;
    }
    final codigo = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const _Escaner()),
    );
    if (codigo == null || !mounted) return;
    bitacora.registrar(camara.nombre, 'Función', 'QR leído: $codigo', TipoEvento.aprobado);
    setState(() {
      folio = codigo;
      origen = 'Escaneado con la cámara';
      rechazado = false;
    });
  }

  void registrarManual() {
    final texto = folioManual.text.trim();
    if (texto.isEmpty) return;
    bitacora.registrar(camara.nombre, 'Alternativa', 'Folio manual: $texto');
    setState(() {
      folio = texto;
      origen = 'Ingreso manual (sin cámara)';
    });
    FocusScope.of(context).unfocus();
  }

  @override
  void dispose() {
    folioManual.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Pagina(
      titulo: camara.nombre,
      children: [
        Encabezado(
          etiqueta: 'Recurso sensible · Cámara',
          titulo: 'Escanear folio QR',
          descripcion: camara.funcion,
        ),
        const TarjetaJustificacion(camara),
        Tarjeta(
          titulo: 'Escáner',
          icono: Icons.qr_code_scanner,
          children: [
            FilledButton.icon(
              onPressed: abrirEscanerQR,
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('Escanear código QR'),
            ),
            const SizedBox(height: 14),
            Salida(
              estado: folio == null ? Estado.normal : Estado.ok,
              child: folio == null
                  ? const Text('Aún no hay folio registrado.')
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Folio: $folio',
                            style: const TextStyle(
                                fontSize: 18, fontWeight: FontWeight.w700)),
                        Text(origen, style: const TextStyle(fontWeight: FontWeight.w400)),
                      ],
                    ),
            ),
          ],
        ),
        TarjetaAlternativa(
          recurso: camara,
          resaltar: rechazado,
          children: [
            TextField(
              controller: folioManual,
              decoration: const InputDecoration(
                labelText: 'Número de folio',
                hintText: 'Ej. FOL-2026-001',
              ),
              onSubmitted: (_) => registrarManual(),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: registrarManual,
              child: const Text('Registrar folio manualmente'),
            ),
          ],
        ),
      ],
    );
  }
}

class _Escaner extends StatefulWidget {
  const _Escaner();

  @override
  State<_Escaner> createState() => _EscanerState();
}

class _EscanerState extends State<_Escaner> {
  bool leido = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: const Text('Apunta al código QR')),
      body: Stack(
        alignment: Alignment.center,
        children: [
          MobileScanner(
            onDetect: (captura) {
              final codigo = captura.barcodes.firstOrNull?.rawValue;
              if (codigo == null || leido) return;
              leido = true;
              Navigator.pop(context, codigo);
            },
            // Si el permiso se revoca o la cámara falla: mensaje, no crash
            errorBuilder: (context, error) => const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'No se pudo abrir la cámara.\nRegresa y usa el ingreso manual de folio.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
          ),
          IgnorePointer(
            child: Container(
              width: 240,
              height: 240,
              decoration: BoxDecoration(
                border: Border.all(color: Colores.naranja, width: 3),
                borderRadius: BorderRadius.circular(16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
