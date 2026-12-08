# Matriz de Permisos · Gestión de Permisos Móviles

**Desarrollo Móvil Integral · Semana 13 · IDGS Décimo Cuatrimestre, Grupo B**
**Objetivo técnico:** implementar permisos seguros en tiempo de ejecución con `permission_handler`.

## 1. Matriz

| Permiso (Android) | Tipo | Justificación funcional | Momento en que se pide | Plan ante rechazo |
|---|---|---|---|---|
| `CAMERA` | Peligroso | Escaneo de códigos QR del folio | Al pulsar «Escanear código QR» | Ingreso manual de folio |
| `ACCESS_FINE_LOCATION` + `ACCESS_COARSE_LOCATION` | Peligroso | Geolocalización del reporte | Al pulsar «Obtener mi ubicación» | Selección manual de la ubicación (dirección o referencia) |
| `RECORD_AUDIO` | Peligroso | Dictado de observaciones | Al pulsar «Dictar con el micrófono» | Entrada por teclado |
| `READ_MEDIA_IMAGES` (+ `READ_MEDIA_VISUAL_USER_SELECTED`) | Peligroso | Evidencia fotográfica del reporte | Al pulsar «Ver mis fotos recientes» | Selector de fotos del sistema, que no requiere permiso |
| `READ_CONTACTS` | Peligroso | Contacto responsable del reporte | Al pulsar «Elegir de mi agenda» | Captura manual de nombre y teléfono |
| `INTERNET` | Normal | Sincronización con API Cloud y dictado en línea | Se concede al instalar | Modo Offline-First local |

`READ_EXTERNAL_STORAGE` (con `maxSdkVersion="32"`) lo agrega el plugin `photo_manager`. Solo se aplica en Android 12 o anterior, donde sustituye a `READ_MEDIA_IMAGES`.

## 2. Ciclo de vida implementado

Todo el flujo está en `lib/permisos/gestor_permisos.dart`, en la función `solicitarPermiso()`:

1. **Verificar estado:** `await permiso.status`. Si el permiso ya está concedido, la función se ejecuta directamente.
2. **Evaluar rationale:** `shouldShowRequestRationale` (solo Android) indica si el usuario ya lo rechazó antes.
3. **Diálogo educativo:** `mostrarDialogoInformativo()` explica el beneficio antes del diálogo del sistema. Tiene un botón «Ahora no» y evita que el sistema operativo bloquee el permiso.
4. **Prompt del sistema:** `await permiso.request()`.
5. **Manejar respuesta:**
   - Concedido: se ejecuta la función.
   - Rechazo temporal: aparece un SnackBar con la alternativa. Se podrá reintentar en la próxima acción del usuario.
   - Rechazo permanente (`isPermanentlyDenied`): aparece un SnackBar con un botón **Ajustes** que llama a `openAppSettings()`.

## 3. Principio de mínimo privilegio

- **Acceso mínimo:**
  - Solo se lee la agenda, nunca se escribe.
  - Solo se leen imágenes, ni videos ni audio.
  - La ubicación es solo «mientras se usa la app», nunca en segundo plano.
- **Momento justo:** cada permiso se pide al usar la función. La pantalla de inicio solo consulta el estado de los permisos.
- **Transparencia total:** antes de cada solicitud aparece un diálogo informativo. En iOS se agregaron las *Purpose Strings* en `Info.plist`.
- **Degradación elegante:** cada pantalla tiene una alternativa que funciona sin permiso.

## 4. Anti-patrones evitados

| Anti-patrón | Cómo se evita |
|---|---|
| Avalancha al iniciar la app | La pantalla de inicio no llama a `.request()`. |
| Bucle infinito de solicitud | Después de un rechazo no se vuelve a pedir el permiso automáticamente: solo cuando el usuario pulsa el botón de nuevo. |
| Permisos huérfanos | Cada `uses-permission` del manifiesto tiene una pantalla que lo usa. En iOS, el Podfile solo activa los macros de los permisos usados. |
| Fallo crítico (crash) | Las llamadas al hardware van dentro de `try/catch`. El escáner tiene `errorBuilder`. La app vuelve a leer el estado de los permisos al regresar de Ajustes (`didChangeAppLifecycleState`). |

## 5. Ubicación en Android 12 o superior

`Permission.locationWhenInUse` solicita FINE y COARSE juntos, como exige Android 12. El usuario puede elegir «Aproximada». La pantalla lo detecta con `Geolocator.getLocationAccuracy()` y muestra **Precisa (FINE)** o **Aproximada (COARSE) · ~3 km**.

## 6. iOS

- **`ios/Runner/Info.plist`:**
  - `NSCameraUsageDescription`
  - `NSLocationWhenInUseUsageDescription`
  - `NSMicrophoneUsageDescription`
  - `NSSpeechRecognitionUsageDescription`
  - `NSPhotoLibraryUsageDescription`
  - `NSContactsUsageDescription`
- **`ios/Podfile`:**
  - `PERMISSION_CAMERA`
  - `PERMISSION_LOCATION_WHENINUSE`
  - `PERMISSION_MICROPHONE`
  - `PERMISSION_SPEECH_RECOGNIZER`
  - `PERMISSION_PHOTOS`
  - `PERMISSION_CONTACTS`

## 7. Evidencia de pruebas

La pantalla **Bitácora** (icono de reloj en la barra superior) registra cada paso del ciclo con su hora. Para cada recurso se toman estas capturas:

1. **Flujo aprobado:** el diálogo informativo, el prompt del sistema con «Permitir» y la función funcionando.
2. **Flujo rechazado:** «Ahora no» o «No permitir», seguido de la tarjeta de alternativa resaltada.
3. **Rechazo permanente y Ajustes:** el SnackBar «Permiso bloqueado» y su botón Ajustes. Se activa el permiso en Ajustes y, al regresar, la Bitácora registra el «Cambio externo».
