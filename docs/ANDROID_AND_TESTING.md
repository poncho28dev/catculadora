# ANDROID_AND_TESTING.md — Integración Android y Estrategia de Pruebas

## 1. Integración y Configuración de Android

### 1.1 Identidad, Compilación y Firma Release
- **`applicationId` y `namespace`:** `com.poncho28dev.catculadora`.
- **SDK y Toolchain (`android/app/build.gradle.kts`, `android/settings.gradle.kts`, `gradle-wrapper.properties`):**
  - **Flutter 3.50.3** (`Dart 3.14.3`), **Gradle 9.5.0**, **Android Gradle Plugin (AGP) 9.3.1** y **Kotlin 2.4.20** (`kotlin { compilerOptions { jvmTarget = JvmTarget.JVM_17 } }`).
  - `compileSdk`, `minSdk`, `targetSdk`, `versionCode` y `versionName` sincronizados con el SDK de Flutter y `pubspec.yaml` (`1.0.0+1`).
  - **Optimización Release (R8):** `isMinifyEnabled = true`, `isShrinkResources = true` y `proguard-rules.pro`.
  - **Firma Release:** lee `android/key.properties` (ignorado en Git; plantilla sin secretos en `android/key.properties.example`) junto con el keystore local (`*.jks`, ignorado en Git). La compilación release requiere credenciales completas y un almacén de firma propio. Para desarrollo local usa debug.
  - **Idiomas por app (Android 13+):** `android:localeConfig="@xml/locales_config"` declarado en `AndroidManifest.xml` para los 5 idiomas soportados (`es`, `en`, `pt`, `fr`, `ja`).
- **Orientación y Ventanas:** sin bloqueo de orientación por defecto (`android:resizeableActivity="true"`), soportando rotación libre, pantalla dividida y plegables, con opción en Ajustes para fijar orientación vertical vía `ScreenOrientationService`.

### 1.2 Privacidad, Modo 100 % Offline y Google Play Billing
- `android/app/src/main/AndroidManifest.xml` **no declara `android.permission.INTERNET`** ni ningún permiso de red o dispositivo.
- **Sin copias externas de datos:** `android:allowBackup="false"`, `android:fullBackupContent="@xml/backup_rules"` y `android:dataExtractionRules="@xml/data_extraction_rules"` excluyen base de datos SQLite y preferencias de respaldos en la nube y transferencias entre dispositivos.
- El acceso a la política de privacidad delega en el navegador externo del sistema mediante `Intent.ACTION_VIEW` (`https://`), manteniendo la app libre de permisos de red.
- **Compras dentro de la app (`in_app_purchase` + `in_app_purchase_android`):** **Catculadora Pro** (`catculadora_pro`) es un pago único vitalicio gestionado por Google Play Billing sin servidores propios del desarrollador. Antes de desbloquear Pro, `ProPurchaseController` valida localmente los campos del recibo de Android (presencia, tipos y `PurchaseStateWrapper.purchased`), ejecuta `completePurchase()` verificando `BillingResponse.ok` con reintento seguro, persiste el estado en caché local para uso sin conexión y sincroniza compras al iniciar o reanudar (`resumed`).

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
  - Respeta interruptores independientes para **sonido de teclas** (`settings.soundEnabled`) y **sonido del gato** (`settings.catSoundEnabled`).
  - Usa `AudioPool` con `AndroidAudioFocus.none` (nunca pausa la música ni podcasts del usuario).
  - En Android, los 4 estilos de pulsación de teclas (`key_tap.wav`, `key_tap_soft.wav`, `key_tap_mechanical.wav`, `key_tap_marimba.wav`) utilizan `PlayerMode.lowLatency` (`SoundPool`, pool de 2–6 reproductores con devolución temporizada a los 100 ms) para sonar en cada pulsación rápida sin bloqueos.
  - `equals_chime.wav`, `cat_purr.wav` y `error_soft.wav` usan `PlayerMode.mediaPlayer` con reciclaje automático al finalizar.

---

## 2. Estrategia y Cobertura de Pruebas

La suite actual cuenta con **143 pruebas repartidas en 23 archivos** bajo `test/`:

```mermaid
flowchart BT
    Unit["1. Unit Tests (Dart Puro): math_engine, CatMoodPolicy, ProPolicy, WindowMetrics, SoundService"]
    Assets["2. Asset, Theme, l10n & Billing Tests: fuentes/audio offline, SVG, Material You, 5 idiomas, Play Billing"]
    Widget["3. Widget, A11y, Lifecycle & Responsive Tests: Calculadora (360-1280dp + 2.0x), Historial + Notas, Onboarding, Tour, Guía Memoria, Ajustes"]
    Unit --> Assets --> Widget
```

### 2.1 Cobertura por Módulo
1. **Motor matemático (`test/core/math_engine/math_engine_service_test.dart`):**
   - Aritmética decimal y racional exacta (`0.1 + 0.2 == 0.3`, `(1 ÷ 3) × 3 == 1`, raíz cuadrada `BigInt` de 32 dígitos, redondeo *half-away-from-zero* y *half-up* en notación científica).
   - Precedencia PEMDAS, multiplicación implícita, variables `Rational`, porcentajes directos y relativos (`200 + 10% == 220`).
   - Trigonométricas e inversas (`sin`/`cos`/`tan`/`asin`/`acos`/`atan`) en `DEG`/`RAD` incluyendo ángulos diminutos sin redondeo prematuro (`sin(0.00000000001°) × 10¹³`).
   - Errores controlados (`divisionByZero`, `domainError`, `syntaxError`, `unbalancedParentheses`, `overflow`) e `isLargeMagnitude`.
2. **Accesibilidad e Internacionalización (`test/core/a11y/`, `test/core/l10n/`):**
   - `a11y_guidelines_test.dart`: valida contraste WCAG AA (`textContrastGuideline`), tamaño mínimo táctil (`androidTapTargetGuideline`), etiquetas semánticas (`labeledTapTargetGuideline`) y ausencia de desbordamientos hasta `TextScaler.linear(2.0)`.
   - `localization_test.dart`: resolución automática y manual de los 5 idiomas (`es`, `en`, `pt`, `fr`, `ja`) y traducción de entidades de dominio.
3. **Temas, Fuentes, Plataforma y Ciclo de Vida (`test/core/theme/`, `test/core/platform/`, `test/core/responsive/`):**
   - Paletas oficiales Claro/Oscuro (contraste inverso WCAG), **paleta dinámica Material You del sistema en modo Sistema**, `JetBrains Mono` con `tabularFigures()`.
   - Verificación física de archivos `.ttf` en `assets/google_fonts/` y los 7 `.wav` válidos en `assets/audio/`.
   - `sound_service_test.dart` y `lifecycle_audio_offline_test.dart`: reproducción concurrente, recuperación de pool, separación sonido teclas/gato, pausado/reanudado de ciclo de vida y operación 100 % sin red.
   - Clasificación de breakpoints (`Compact`, `Medium`, `Expanded`, `isShortHeight`).
4. **Calculadora y Matriz Responsive (`test/features/calculator/`, `test/widget_test.dart`):**
   - Lógica completa de `CalculatorController` (entrada, paréntesis inteligente `( )`, borrado `⌫`, memoria `MC/MR/M+/M−` exacta, modo científico e `INV`, vista previa, encadenamiento exacto transparente, protección de doble `=`, auto-encapsulado de bases negativas y notas tras `=`).
   - Cero `RenderFlex overflowed` en:
     - `360 × 640 dp` (`Compact` pequeño) y `TextScaler.linear(1.5)` / `2.0`
     - `412 × 915 dp` (`Compact` estándar)
     - `800 × 360 dp` (`Medium` + `isShortHeight` horizontal)
     - `720 × 960 dp` (`Medium` plegable/tablet vertical)
     - `1280 × 800 dp` (`Expanded` tablet horizontal)
5. **Mascota (`test/features/cat_companion/`):**
   - Transiciones de `CatMoodPolicy`, desactivación individual/conjunta de estados, renderizado de los 6 pelajes en SVG, caricias y ocultamiento en Modo Profesional.
   - Integridad de las capas vectoriales en `assets/svg/cat_black_layered.svg` y `cat_white_layered.svg`.
6. **Historial, Notas, SQLite y Privacidad (`test/features/history/`):**
   - Persistencia SQLite v5 (valor `Rational` y su procedencia, notas con grafemas completos y `note_search`), creación/edición/borrado de notas, búsqueda literal y reutilización exacta (`history_feature_test.dart`).
   - Integridad tras borrado/vaciado frente a lecturas retrasadas o fallidas, paginación >500 entradas y grafemas Unicode (`history_privacy_test.dart`).
   - Migraciones reales SQLite FFI `v0`/`v1`/`v2`/`v3` → `v4`, búsqueda literal (`%`, `_`, tildes, emojis) y paginación (`history_sqlite_test.dart`).
7. **Onboarding, Tour y Guía de Memoria (`test/features/onboarding/`):**
   - Flujo inicial de 3 pasos (personalización 100 % gratuita sin pelajes Pro, ejemplo de nota en paso 2), omitir y replay desde Ajustes.
   - Recorrido guiado *spotlight* de **4 pasos** sobre la calculadora (incluyendo notas y copia rápida).
   - Guía interactiva de memoria (5 pasos + práctica libre) sin overflow en `360 × 640` a `TextScaler 1.5x`.
8. **Catculadora Pro y Facturación (`test/features/pro/`):**
   - `pro_freemium_test.dart`: reglas gratuitas vs. Pro, vistas previas interactivas (`ProPreviewBanner`) y pantalla de actualización.
   - `pro_billing_validation_test.dart`: validación local estricta de recibos Google Play, verificación `BillingResponse.ok` en `completePurchase`, reintentos, restauración (`itemAlreadyOwned`, `nothingToRestore`, `verificationFailed`) y sincronización sin banner duplicado.
9. **Ajustes (`test/features/settings/settings_screen_test.dart`):**
   - Navegación a las 4 subpantallas, interruptores separados de sonido teclas/gato, selector de idioma/rotación, enlace externo de política de privacidad y `NavigationRail` de 3 módulos en `Expanded` (`1280 × 800`).

---

## 3. Puertas de Calidad (Quality Gates)

Antes de cada commit o compilación de lanzamiento (`.aab` / `.apk`):
1. `dart format --output=none --set-exit-if-changed lib test` → **0 archivos fuera de formato**.
2. `flutter analyze --no-pub --no-fatal-infos` → **0 errores y 0 advertencias** *(en Flutter 3.50.3 existen avisos informativos `deprecated_member_use` propios de la transición de `material.dart`)*.
3. `flutter test --no-pub` → **100 % de pruebas en verde (143/143)**.
4. Compilación de verificación release: `flutter build appbundle --release`.
