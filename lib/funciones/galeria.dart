import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:photo_manager/photo_manager.dart';

import '../permisos/bitacora.dart';
import '../permisos/gestor_permisos.dart';
import '../permisos/recursos.dart';
import '../tema.dart';
import 'comun.dart';

/// READ_MEDIA_IMAGES → mostrar las fotos recientes para elegir evidencia.
/// Alternativa: selector de fotos del sistema, que no necesita permiso.
class Galeria extends StatefulWidget {
  const Galeria({super.key});

  @override
  State<Galeria> createState() => _GaleriaState();
}

class _GaleriaState extends State<Galeria> {
  List<AssetEntity>? fotos;
  bool parcial = false;
  bool cargando = false;
  bool rechazado = false;
  Uint8List? evidencia;
  String origen = '';

  Future<void> verFotosRecientes() async {
    final ok = await solicitarPermiso(context, multimedia);
    if (!mounted) return;
    if (!ok) {
      setState(() => rechazado = true);
      return;
    }
    setState(() {
      cargando = true;
      rechazado = false;
    });
    try {
      final estado = await Permission.photos.status;
      // El permiso ya lo gestionó permission_handler
      await PhotoManager.setIgnorePermissionCheck(true);
      final albumes = await PhotoManager.getAssetPathList(
        type: RequestType.image,
        onlyAll: true,
      );
      final lista = albumes.isEmpty
          ? <AssetEntity>[]
          : await albumes.first.getAssetListPaged(page: 0, size: 30);
      bitacora.registrar(multimedia.nombre, 'Función',
          '${lista.length} fotos visibles${estado.isLimited ? ' (acceso parcial)' : ''}',
          TipoEvento.aprobado);
      setState(() {
        fotos = lista;
        parcial = estado.isLimited;
      });
    } catch (e) {
      setState(() => fotos = []);
      bitacora.registrar(multimedia.nombre, 'Función', 'Error: $e', TipoEvento.rechazado);
    } finally {
      if (mounted) setState(() => cargando = false);
    }
  }

  Future<void> elegirFoto(AssetEntity foto) async {
    final datos = await foto.thumbnailDataWithSize(const ThumbnailSize(900, 900));
    if (datos == null || !mounted) return;
    setState(() {
      evidencia = datos;
      origen = 'Galería (permiso READ_MEDIA_IMAGES)';
    });
  }

  /// Photo Picker de Android: el usuario elige una foto y la app solo recibe esa.
  Future<void> usarSelectorDelSistema() async {
    final archivo = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1200,
    );
    if (archivo == null) return;
    final datos = await archivo.readAsBytes();
    if (!mounted) return;
    bitacora.registrar(multimedia.nombre, 'Alternativa', 'Foto elegida sin permiso');
    setState(() {
      evidencia = datos;
      origen = 'Selector del sistema (sin permiso)';
    });
  }

  Future<void> elegirMasFotos() async {
    await PhotoManager.presentLimited(type: RequestType.image);
    await verFotosRecientes();
  }

  Widget cuadricula() {
    final lista = fotos;
    if (cargando) return const Center(child: CircularProgressIndicator());
    if (lista == null) return Salida.texto('Pulsa el botón para ver tus fotos.');
    if (lista.isEmpty) return Salida.texto('No hay fotos para mostrar.');
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 6,
      crossAxisSpacing: 6,
      children: [
        for (final f in lista)
          InkWell(
            onTap: () => elegirFoto(f),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: FutureBuilder<Uint8List?>(
                future: f.thumbnailDataWithSize(const ThumbnailSize(240, 240)),
                builder: (_, snap) => snap.data == null
                    ? Container(color: Colores.fondo2)
                    : Image.memory(snap.data!, fit: BoxFit.cover),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Pagina(
      titulo: multimedia.nombre,
      children: [
        Encabezado(
          etiqueta: 'Recurso sensible · Multimedia',
          titulo: 'Evidencia fotográfica',
          descripcion: multimedia.funcion,
        ),
        const TarjetaJustificacion(multimedia),
        if (evidencia != null)
          Tarjeta(
            titulo: 'Evidencia adjunta',
            icono: Icons.check_circle,
            pista: origen,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.memory(evidencia!, height: 220, fit: BoxFit.cover),
              ),
            ],
          ),
        Tarjeta(
          titulo: 'Fotos recientes',
          icono: Icons.photo_library,
          pista: 'Acceso granular: solo imágenes, nada de videos ni audio.',
          children: [
            FilledButton.icon(
              onPressed: cargando ? null : verFotosRecientes,
              icon: const Icon(Icons.photo_library),
              label: const Text('Ver mis fotos recientes'),
            ),
            if (parcial) ...[
              const SizedBox(height: 12),
              Salida(
                estado: Estado.aviso,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Acceso parcial: solo ves las fotos que elegiste.'),
                    TextButton(onPressed: elegirMasFotos, child: const Text('Elegir más fotos')),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),
            cuadricula(),
          ],
        ),
        TarjetaAlternativa(
          recurso: multimedia,
          resaltar: rechazado,
          children: [
            OutlinedButton.icon(
              onPressed: usarSelectorDelSistema,
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: const Text('Elegir una foto con el selector del sistema'),
            ),
            const SizedBox(height: 6),
            const Text(
              'El selector de Android entrega solo la foto elegida, así que no requiere '
              'permiso: es el principio de mínimo privilegio.',
              style: TextStyle(color: Colores.tintaSuave, fontSize: 13.5),
            ),
          ],
        ),
      ],
    );
  }
}
