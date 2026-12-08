# Práctica 13 · Gestión y Políticas de Permisos Móviles

**Desarrollo Móvil Integral · Semana 13**
IDGS Décimo Cuatrimestre, Grupo B · Universidad Tecnológica de Xicotepec de Juárez

App en Flutter que solicita permisos sensibles del teléfono **en tiempo de ejecución**. Usa `permission_handler`, muestra diálogos informativos y maneja los rechazos. Cada permiso:

- se pide solo cuando se usa la función (momento justo),
- se explica antes de mostrar el diálogo del sistema, y
- tiene una alternativa si el usuario lo rechaza (degradación elegante).

<p>
  <img src="docs/capturas/01_inicio.png" width="160" alt="Inicio">
  <img src="docs/capturas/03_camara.png" width="200" alt="Pantalla de cámara">
  <img src="docs/capturas/04_dialogo_informativo.png" width="200" alt="Diálogo informativo">
  <img src="docs/capturas/05_alternativa_rechazo.png" width="200" alt="Alternativa tras rechazo">
</p>

## Entregables

| Entregable | Dónde está |
|---|---|
| 1. Matriz de permisos | [docs/MATRIZ_PERMISOS.md](docs/MATRIZ_PERMISOS.md), también visible dentro de la app |
| 2. Código fuente | Este repositorio |
| 3. Evidencia de pruebas | [docs/capturas/](docs/capturas/) y el documento Word [docs/Documento_Gestion_de_Permisos.docx](docs/Documento_Gestion_de_Permisos.docx) |

## Recursos sensibles

| Recurso | Permiso Android | Función | Alternativa si se rechaza |
|---|---|---|---|
| Cámara | `CAMERA` | Escanear el código QR del folio | Ingreso manual de folio |
| Ubicación | `ACCESS_FINE_LOCATION` + `ACCESS_COARSE_LOCATION` | Coordenadas del reporte, indicando si son precisas o aproximadas | Escribir la dirección |
| Micrófono | `RECORD_AUDIO` | Dictado de observaciones por voz | Teclado |
| Multimedia | `READ_MEDIA_IMAGES` | Elegir una foto de la galería como evidencia | Selector de fotos del sistema, que no requiere permiso |
| Contactos | `READ_CONTACTS` | Elegir a la persona responsable | Captura manual de nombre y teléfono |
| Internet | `INTERNET` (normal) | Sincronización y dictado en línea | Modo offline |

## Ciclo de vida de un runtime permission

Implementado en [`lib/permisos/gestor_permisos.dart`](lib/permisos/gestor_permisos.dart), función `solicitarPermiso()`:

1. **Verificar estado:** `await permiso.status`
2. **Evaluar rationale:** `shouldShowRequestRationale` indica si el usuario ya lo rechazó antes
3. **Diálogo educativo:** `showDialog` con «Ahora no» / «Continuar»
4. **Prompt del sistema:** `await permiso.request()`
5. **Manejar respuesta:** ejecutar la función, mostrar la alternativa o, si el permiso quedó bloqueado, mostrar un `SnackBar` con un botón que llama a `openAppSettings()`

```dart
final estado = await r.permiso.status;                    // 1
if (estaPermitido(estado)) return true;
if (estado.isPermanentlyDenied) { gestionarRechazoPermiso(context, r); return false; }
final rechazoPrevio = await r.permiso.shouldShowRequestRationale;   // 2
final continuar = await mostrarDialogoInformativo(context, r,       // 3
    rechazoPrevio: rechazoPrevio);
if (!continuar) return false;              // → alternativa
final resultado = await r.permiso.request();                        // 4
if (estaPermitido(resultado)) return true;                          // 5
if (resultado.isPermanentlyDenied) gestionarRechazoPermiso(context, r);
return false;
```

## Anti-patrones evitados

- **Avalancha al iniciar:** la pantalla de inicio solo consulta el estado de los permisos; no pide ninguno.
- **Bucle infinito:** después de un rechazo, la app no vuelve a pedir el permiso por su cuenta.
- **Permisos huérfanos:** cada `uses-permission` del manifiesto tiene una pantalla que lo usa.
- **Crash:** las llamadas al hardware van en `try/catch`. Además, la app vuelve a leer los permisos al regresar de Ajustes (`didChangeAppLifecycleState`).

## Estructura

```
lib/
├── main.dart
├── tema.dart                    # colores y componentes visuales
├── permisos/
│   ├── gestor_permisos.dart     # ciclo de vida de 5 pasos
│   ├── recursos.dart            # justificación y alternativa de cada permiso
│   └── bitacora.dart            # registro de eventos (evidencia)
├── funciones/                   # una pantalla por recurso
│   ├── camara_qr.dart
│   ├── ubicacion_gps.dart
│   ├── dictado.dart
│   ├── galeria.dart
│   └── agenda.dart
└── pantallas/
    ├── inicio.dart
    ├── matriz.dart
    └── bitacora_pantalla.dart
android/app/src/main/AndroidManifest.xml   # permisos declarados y comentados
ios/Runner/Info.plist                      # Purpose Strings
ios/Podfile                                # macros de permission_handler
docs/                                      # matriz, documento y capturas
```

## Configuración relevante

- **`pubspec.yaml`:**
  - `permission_handler`
  - `mobile_scanner`
  - `geolocator`
  - `speech_to_text`
  - `photo_manager`
  - `image_picker`
  - `flutter_contacts`
- **Android** ([`android/app/build.gradle.kts`](android/app/build.gradle.kts)):
  - `compileSdk = 37`. El PDF pide como mínimo 34, pero `permission_handler_android` exige 37.
  - `minSdk` 24, que pide `flutter_contacts`.
- **Android 13+:** `READ_MEDIA_IMAGES` es granular. En Android 14+ también se maneja el acceso parcial a las fotos.
- **Android 12+:** la ubicación pide FINE y COARSE juntos, y el usuario puede elegir «aproximada».
- **iOS:**
  - [`Info.plist`](ios/Runner/Info.plist) con un `UsageDescription` por permiso.
  - [`Podfile`](ios/Podfile) que activa solo los macros `PERMISSION_*` usados.

## Cómo ejecutarlo

Requisitos: Flutter 3.47 o superior y un teléfono Android con la depuración USB activada.

```bash
flutter pub get
flutter devices          # verificar que aparece el teléfono
flutter run              # instala y abre la app
flutter test             # pruebas automáticas
```

Para generar el APK: `flutter build apk --release`. El archivo queda en `build/app/outputs/flutter-apk/app-release.apk`.

**Probado en:** Samsung SM A566E con Android 17 (API 37). La configuración de iOS no se compiló porque se requiere una Mac.

## Cómo probar los tres flujos

1. **Aprobado:** abre un recurso, toca «Continuar» y luego «Permitir». La función se ejecuta.
2. **Rechazado:** toca «Ahora no» o «No permitir». Se resalta la alternativa y la app sigue funcionando.
3. **Bloqueado y Ajustes:** rechaza dos veces. Aparece el aviso «Permiso bloqueado» con el botón **Ajustes**. Activa el permiso ahí y regresa a la app.

La pantalla **Bitácora** (icono 🕘) registra cada paso con su hora.
