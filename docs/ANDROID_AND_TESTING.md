# ANDROID_AND_TESTING.md — Integración Android y Estrategia de Pruebas

## 1. Integración y Configuración de Android

### 1.1 Identidad, Compilación y Firma Release
- **`applicationId` y `namespace`:** `com.poncho28dev.catculadora`.
- **SDK y Toolchain (`android/app/build.gradle.kts`):**
  - `compileSdk`, `minSdk`, `targetSdk`, `versionCode` y `versionName` sincronizados con el SDK de Flutter y `pubspec.yaml` (`1.0.0+1`).
  - Java 17 / Kotlin JVM 17.
  - **Optimización Release (R8):** `isMinifyEnabled = true`, `isShrinkResources = true` y `proguard-rules.pro`.
  - **Firma Release:** lee `android/key.properties` (ignorado en Git; plantilla sin secretos en `android/key.properties.example`) junto con el keystore local (`*.jks`, ignorado en Git). Si no existe `key.properties`, compila automáticamente con firma de depuración para desarrollo local.
- **Orientación y Ventanas:** sin bloqueo de orientación (`android:resizeableActivity="true"`), soportando rotación libre, pantalla dividida y plegables.

### 1.2 Privacidad y Modo 100 % Offline
- `android/app/src/main/AndroidManifest.xml` **no declara `android.permission.INTERNET`** ni ningún permiso de red o dispositivo.
- **Sin copias externas de datos:** `android:allowBackup="false"`, `android:fullBackupContent="@xml/backup_rules"` y `android:dataExtractionRules="@xml/data_extraction_rules"` excluyen base de datos SQLite y preferencias de respaldos en la nube y transferencias entre dispositivos.
- El acceso a la política de privacidad delega en el navegador externo del sistema mediante `Intent.ACTION_VIEW` (`https://`), manteniendo la app libre de permisos de red.

### 1.3 Edge-to-Edge, Splash Screen y Predictive Back
1. **Edge-to-Edge nativo (`MainActivity.kt` + `system_ui_config.dart`):**
   - `WindowCompat.setDecorFitsSystemWindows(window, false)`, barras transparentes y `isNavigationBarContrastEnforced = false` / `isStatusBarContrastEnforced = false` en Android 10+ (API 29+).
   - `SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge)` al iniciar y `AnnotatedRegion<SystemUiOverlayStyle>` reactivo al brillo efectivo.
2. **Splash Screen nativo:**
   - Configurado en `drawable/splash_icon.xml`, `values-v31/styles.xml` y `values-night-v31/styles.xml` con colores coherentes al ícono y temas Claro/Oscuro.
3. **Predictive Back Gesture (Android 14+):**
   - `android:enableOnBackInvokedCallback="true"` en `AndroidManifest.xml`.
   - `PredictiveBackPageTransitionsBuilder()` en `AppTheme` y `PopScope` en rutas secundarias (Historial, Ajustes, subpantallas de Ajustes y Guía de memoria).

### 1.4 Canales Nativos (`MethodChannel` en `MainActivity.kt`)
Catculadora integra tres canales nativos livianos sin dependencias externas:
1. **`com.poncho28dev.catculadora/screen_awake`** (`setKeepScreenOn`): activa/desactiva `WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON` según el ajuste *Mantener pantalla encendida*.
2. **`com.poncho28dev.catculadora/external_link`** (`openExternalUrl`): valida esquema `https` y abre la URL en el navegador externo con `Intent.ACTION_VIEW` + `CATEGORY_BROWSABLE`.
3. **`com.poncho28dev.catculadora/system_palette`** (`getSystemPalette`): en Android 12+ (`Build.VERSION_CODES.S`), devuelve `system_accent1_500`, `system_accent2_500` y `system_accent3_500` vía `ContextCompat.getColor` para alimentar el tema dinámico Material You cuando el usuario elige **Tema → Sistema** (devuelve `null` en Android < 12).

### 1.5 Respuesta Háptica y Audio Offline
- **`HapticService`** (respetando `settings.hapticsEnabled`):
  - Dígitos y constantes → `HapticFeedback.selectionClick()`
  - Operadores y teclas científicas → `HapticFeedback.lightImpact()`
  - Botón `=` y `AC` → `HapticFeedback.mediumImpact()`
  - Error matemático → `HapticFeedback.heavyImpact()`
  - Caricia a la mascota → `HapticFeedback.lightImpact()`
- **`OfflineSoundService`** (`audioplayers`, 100 % offline desde `assets/audio/`):
  - Usa `AudioPool` con `AndroidAudioFocus.none` (nunca pausa la música ni podcasts del usuario).
  - En Android, `key_tap.wav` utiliza `PlayerMode.lowLatency` (`SoundPool`, pool de 2–6 reproductores con devolución temporizada a los 100 ms) para sonar en cada pulsación rápida sin bloqueos.
  - `equals_chime.wav`, `cat_purr.wav` y `error_soft.wav` usan `PlayerMode.mediaPlayer` con reciclaje automático al finalizar.

---

## 2. Estrategia y Cobertura de Pruebas

La suite actual cuenta con **102 pruebas repartidas en 17 archivos** bajo `test/`:

```mermaid
flowchart BT
    Unit["1. Unit Tests (Dart Puro): math_engine, CatMoodPolicy, WindowMetrics, SoundService"]
    Assets["2. Asset & Theme Tests: fuentes offline, audio WAV offline, SVG por capas, Material You y temas"]
    Widget["3. Widget, Privacy & Responsive Tests: Calculadora (360-1280dp + 1.5x), Historial, Onboarding, Tour, Guía Memoria, Ajustes"]
    Unit --> Assets --> Widget
```

### 2.1 Cobertura por Módulo
1. **Motor matemático (`test/core/math_engine/math_engine_service_test.dart`):**
   - Aritmética decimal y racional exacta (`0.1 + 0.2 == 0.3`, `(1 ÷ 3) × 3 == 1`, redondeo *half-away-from-zero*).
   - Precedencia PEMDAS, multiplicación implícita, porcentajes directos y relativos (`200 + 10% == 220`).
   - Trigonométricas `DEG`/`RAD` incluyendo ángulos diminutos sin redondeo prematuro (`sin(0.00000000001°) × 10¹³`).
   - Errores controlados (`divisionByZero`, `domainError`, `syntaxError`, `unbalancedParentheses`, `overflow`) e `isLargeMagnitude`.
2. **Temas, Fuentes y Plataforma (`test/core/theme/`, `test/core/platform/`, `test/core/responsive/`):**
   - Paletas oficiales Claro/Oscuro, **paleta dinámica Material You del sistema en modo Sistema**, `JetBrains Mono` con `tabularFigures()`.
   - Verificación física de archivos `.ttf` en `assets/google_fonts/` y `.wav` válidos en `assets/audio/`.
   - Pruebas de `OfflineSoundService` (reproducción concurrente, recuperación de pool y `dispose`).
   - Clasificación de breakpoints (`Compact`, `Medium`, `Expanded`, `isShortHeight`).
3. **Calculadora y Matriz Responsive (`test/features/calculator/`, `test/widget_test.dart`):**
   - Lógica completa de `CalculatorController` (entrada, paréntesis inteligente `( )`, borrado `⌫`, memoria `MC/MR/M+/M−`, modo científico, vista previa).
   - Cero `RenderFlex overflowed` en:
     - `360 × 640 dp` (`Compact` pequeño) y `TextScaler.linear(1.5)`
     - `412 × 915 dp` (`Compact` estándar)
     - `800 × 360 dp` (`Medium` + `isShortHeight` horizontal)
     - `720 × 960 dp` (`Medium` plegable/tablet vertical)
     - `1280 × 800 dp` (`Expanded` tablet horizontal)
4. **Mascota (`test/features/cat_companion/`):**
   - Transiciones de `CatMoodPolicy`, renderizado de los 6 pelajes en SVG, caricias y ocultamiento en Modo Profesional.
   - Integridad de las capas vectoriales en `assets/svg/cat_black_layered.svg` y `cat_white_layered.svg`.
5. **Historial y Privacidad (`test/features/history/`):**
   - Persistencia, búsqueda, reutilización y borrado (`history_feature_test.dart`).
   - Integridad tras borrado/vaciado frente a lecturas retrasadas o fallidas (`history_privacy_test.dart`).
6. **Onboarding, Tour y Guía de Memoria (`test/features/onboarding/`):**
   - Flujo inicial de 3 pasos, personalización en vivo, omitir y replay desde Ajustes.
   - Recorrido guiado *spotlight* de 5 pasos sobre la calculadora.
   - Guía interactiva de memoria (5 pasos + práctica libre) sin overflow en `360 × 640` a `TextScaler 1.5x`.
7. **Ajustes (`test/features/settings/settings_screen_test.dart`):**
   - Navegación a todas las subpantallas, enlace externo de política de privacidad y `NavigationRail` de 3 módulos en `Expanded` (`1280 × 800`).

---

## 3. Puertas de Calidad (Quality Gates)

Antes de cada commit o compilación de lanzamiento (`.aab` / `.apk`):
1. `dart format --output=none --set-exit-if-changed lib test` → **0 archivos fuera de formato**.
2. `flutter analyze --no-pub` → **No issues found!**.
3. `flutter test --no-pub` → **100 % de pruebas en verde (102/102)**.
4. Compilación de verificación release: `flutter build appbundle --release`.
