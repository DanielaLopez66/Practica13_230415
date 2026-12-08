import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

/// Un recurso sensible del teléfono y todo lo que la app sabe de él:
/// qué permiso usa, para qué lo necesita y qué hace si se lo niegan.
/// Es la "Matriz de Permisos" convertida en datos.
class Recurso {
  const Recurso({
    required this.nombre,
    required this.icono,
    required this.permiso,
    required this.permisoAndroid,
    required this.funcion,
    required this.justificacion,
    required this.alternativa,
    required this.tituloDialogo,
    required this.mensajeDialogo,
  });

  final String nombre;
  final IconData icono;

  /// Permiso de permission_handler que se solicita en tiempo de ejecución
  final Permission permiso;

  /// Nombre del permiso tal como aparece en AndroidManifest.xml
  final String permisoAndroid;

  /// Qué hace la pantalla
  final String funcion;

  /// Justificación funcional (por qué es indispensable)
  final String justificacion;

  /// Plan ante rechazo (degradación elegante)
  final String alternativa;

  /// Textos del diálogo informativo (Paso 3)
  final String tituloDialogo;
  final String mensajeDialogo;
}

const camara = Recurso(
  nombre: 'Cámara',
  icono: Icons.qr_code_scanner,
  permiso: Permission.camera,
  permisoAndroid: 'CAMERA',
  funcion: 'Escanear el código QR del folio',
  justificacion: 'Escaneo de códigos QR',
  alternativa: 'Ingreso manual de folio',
  tituloDialogo: 'Acceso a Cámara Requerido',
  mensajeDialogo:
      'Necesitamos la cámara para escanear el código QR de tu folio. '
      'Solo se usa mientras el escáner está abierto y no se guardan fotos.',
);

const ubicacion = Recurso(
  nombre: 'Ubicación (GPS)',
  icono: Icons.location_on,
  // "Solo mientras se usa la app": nunca ubicación en segundo plano
  permiso: Permission.locationWhenInUse,
  permisoAndroid: 'ACCESS_FINE_LOCATION + ACCESS_COARSE_LOCATION',
  funcion: 'Adjuntar las coordenadas al reporte',
  justificacion: 'Geolocalización de reporte',
  alternativa: 'Selección manual de la ubicación',
  tituloDialogo: 'Acceso a tu Ubicación',
  mensajeDialogo:
      'Usamos tu ubicación solo en el momento de registrar el reporte, para '
      'adjuntar las coordenadas. Puedes elegir "aproximada" si lo prefieres. '
      'Nunca se consulta en segundo plano.',
);

const microfono = Recurso(
  nombre: 'Micrófono',
  icono: Icons.mic,
  permiso: Permission.microphone,
  permisoAndroid: 'RECORD_AUDIO',
  funcion: 'Dictar las observaciones por voz',
  justificacion: 'Dictado de observaciones',
  alternativa: 'Entrada por teclado',
  tituloDialogo: 'Acceso al Micrófono',
  mensajeDialogo:
      'El micrófono se usa solo mientras el dictado está activo, para '
      'convertir tu voz en texto. No se graba ni se guarda audio.',
);

const multimedia = Recurso(
  nombre: 'Multimedia (fotos)',
  icono: Icons.photo_library,
  permiso: Permission.photos,
  permisoAndroid: 'READ_MEDIA_IMAGES',
  funcion: 'Adjuntar una foto de evidencia desde la galería',
  justificacion: 'Evidencia fotográfica del reporte',
  alternativa: 'Selector de fotos del sistema (sin permiso)',
  tituloDialogo: 'Acceso a tus Fotos',
  mensajeDialogo:
      'Para mostrarte tus fotos recientes y que elijas la evidencia. '
      'Solo se leen imágenes (no videos ni audio). En Android 14 puedes '
      'permitir únicamente las fotos que tú elijas.',
);

const contactos = Recurso(
  nombre: 'Contactos',
  icono: Icons.contacts,
  permiso: Permission.contacts,
  permisoAndroid: 'READ_CONTACTS',
  funcion: 'Elegir un contacto responsable del reporte',
  justificacion: 'Contacto responsable del reporte',
  alternativa: 'Captura manual de nombre y teléfono',
  tituloDialogo: 'Acceso a tus Contactos',
  mensajeDialogo:
      'Leemos tu agenda solo para que elijas a la persona responsable. '
      'Tus contactos no se suben a ningún servidor ni se modifican.',
);

/// Los cinco recursos sensibles del laboratorio
const recursos = [camara, ubicacion, microfono, multimedia, contactos];
