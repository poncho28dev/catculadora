# ANDROID_AND_TESTING.md — Integración Android y Estrategia de Pruebas

## 1. Requisitos Específicos de Android

### 1.1 Versiones de SDK y Compilación
- **`minSdk`:** `24` (Android 7.0 — cobertura amplia con soporte completo de Flutter moderno y `audioplayers`).
- **`compileSdk` / `targetSdk`:** `35` (Android 15 — garantiza cumplimiento con Edge-to-Edge obligatorio y Predictive Back).
- **Orientación:** Sin bloqueo de orientación en `AndroidManifest.xml` (`android:resizeableActivity="true"`), permitiendo rotación libre, pantalla dividida y plegables.
- **Privacidad / 100 % Offline:**
  - `android/app/src/main/AndroidManifest.xml` **no debe declarar** `android.permission.INTERNET` ni permisos innecesarios.
  - Solo `android/app/src/debug/AndroidManifest.xml` conserva `INTERNET` de forma automática para el tooling de desarrollo de Flutter.

### 1.2 Edge-to-Edge Obligatorio
1. **Lado nativo (`MainActivity.kt`):**
   - Invocar `enableEdgeToEdge()` (desde `androidx.activity.enableEdgeToEdge` con `FlutterFragmentActivity` o `FlutterActivity` compatible con `WindowCompat.setDecorFitsSystemWindows(window, false)`).
   - Configurar colores transparentes en `statusBarColor` y `navigationBarColor` y deshabilitar el contraste forzado de Android 10+ cuando el tema controle el contraste (`isNavigationBarContrastEnforced = false`).
2. **Lado Flutter (`lib/core/platform/system_ui_config.dart`):**
   - Ejecutar `SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge)` al iniciar la aplicación.
   - Envolver la app con `AnnotatedRegion<SystemUiOverlayStyle>` reactivo al brillo efectivo del tema (`Light` → iconos oscuros; `Dark` → iconos claros).
   - Aplicar `SafeArea` de forma granular para que el fondo de la pantalla cubra de borde a borde mientras el contenido respete los *insets* del sistema y recortes de cámara (*display cutouts*).

### 1.3 Predictive Back Gesture (Android 14+)
1. En `android/app/src/main/AndroidManifest.xml`, habilitar en `<application>`:
   ```xml
   android:enableOnBackInvokedCallback="true"
   ```
2. En `ThemeData`, configurar `pageTransitionsTheme` con `PredictiveBackPageTransitionsBuilder()` para `TargetPlatform.android`.
3. En rutas secundarias y paneles modales (Conversor, Historial, Ajustes), usar `PopScope` correctamente para permitir la animación predictiva nativa de retroceso sin interceptaciones innecesarias.

### 1.4 Respuesta Háptica (`HapticFeedback`) y Audio Offline
- **`HapticService`** (respetando la preferencia de `settings`):
  - Dígitos y constantes → `HapticFeedback.selectionClick()`
  - Operadores y teclas científicas → `HapticFeedback.lightImpact()`
  - Botón `=` y `AC` → `HapticFeedback.mediumImpact()`
  - Error matemático → `HapticFeedback.heavyImpact()` o doble pulsación sutil
  - Caricia a la mascota (`playful`) → `HapticFeedback.lightImpact()`
- **`SoundService`** (`audioplayers`, 100 % offline):
  - Precarga en memoria de efectos cortos desde `assets/audio/` usando `AssetSource` y `ReleaseMode.stop` con `PlayerMode.lowLatency`.
  - Respeta siempre el ajuste del usuario (por defecto sutil o configurable) y nunca lanza excepciones si el audio del sistema está silenciado o no disponible en pruebas.

---

## 2. Estrategia de Pruebas y Pirámide de Calidad

```mermaid
flowchart BT
    Unit["1. Unit Tests (Dart Puro): math_engine, converter, CatMoodPolicy, Theme Contraste Inverso"]
    Widget["2. Widget & Responsive Tests: Display, Keypad, CatAvatar fallback, Layouts 360dp/600dp/840dp"]
    Integration["3. Integration & Android Smoke Tests: Flujos E2E, Persistencia SQLite, Edge-to-Edge"]
    Unit --> Widget --> Integration
```

### 2.1 Pruebas Unitarias (Obligatorias desde Fase 1)
1. **`test/core/math_engine/`:**
   - Precisión decimal: `0.1 + 0.2 == 0.3`, `0.3 - 0.1 == 0.2`, `19.99 * 3 == 59.97`, `1 / 8 == 0.125`.
   - Precedencia PEMDAS: `2 + 3 * 4 == 14`, `(2 + 3) * 4 == 20`, `2 ^ 3 ^ 2 == 512`, `-2 ^ 2 == -4`, `(-2) ^ 2 == 4`.
   - Multiplicación implícita: `2(3+4) == 14`, `2π`, `(2+1)(3+1) == 12`, `2sin(30) == 1` (en `DEG`).
   - Porcentajes: `50% == 0.5`, `200 + 10% == 220`, `200 - 15% == 170`, `200 * 10% == 20`.
   - Científicas `DEG` y `RAD`: `sin(30°) == 0.5`, `sin(180°) == 0`, `cos(90°) == 0`, `tan(45°) == 1`, `sin(π/2) == 1` (en `RAD`), `ln(e) == 1`, `log(1000) == 3`, `√144 == 12`, `0! == 1`, `5! == 120`, `20! == 2432902008176640000`.
   - Manejo seguro de errores: división por cero (`1/0`, `5/(2-2)`), dominio (`√(-4)`, `ln(0)`, `log(-1)`, `tan(90°)` en `DEG`, `(-1)!`, `2.5!`), sintaxis (`+`, `2+*3`, `((2+3)`), desbordamiento (`171!`, `10^500`), expresión vacía.
   - Bandera `isLargeMagnitude`: verifica `999999` (`false`) vs `1000000` (`true`).
2. **`test/core/theme/`:**
   - Verifica que `AppTheme.light` resuelva `CatAppearance.blackCat` y los colores exactos `#FFF3E2`, `#FFE2BC`, `#E99B4D`, `#2D241E`.
   - Verifica que `AppTheme.dark` resuelva `CatAppearance.whiteCat` y los colores exactos `#16151C`, `#23212D`, `#9674CC`, `#F4F0FF`.
   - Verifica que `JetBrains Mono` incluya `FontFeature.tabularFigures()` en estilos numéricos.
3. **`test/features/cat_companion/`:**
   - Transiciones de `CatMoodPolicy`: `happy` → `confused` en error, `happy` → `surprised` en magnitud grande, inactividad → `sleepy`, toque → `playful` → retorno a `happy`.
4. **`test/features/converter/`:**
   - Conversiones exactas ida y vuelta para las 5 categorías (incluyendo temperaturas negativas `-40°C == -40°F` y `0°C == 273.15K`, y diferencia SI vs IEC en datos).

### 2.2 Pruebas de Widgets y Responsive (Matriz de Pantallas)
Todo widget principal de pantalla se prueba con `tester.view.physicalSize` y `devicePixelRatio = 1.0` asegurando **cero excepciones de `RenderFlex overflowed`**:
- Teléfono pequeño vertical: `360 x 640 dp` (`Compact`)
- Teléfono estándar vertical: `412 x 915 dp` (`Compact`)
- Teléfono en horizontal: `800 x 360 dp` (`Medium` + `isShortHeight`)
- Plegable / tablet vertical: `720 x 960 dp` (`Medium`)
- Tablet horizontal: `1280 x 800 dp` (`Expanded`)
- Escala de texto grande (`TextScaler.linear(1.5)`) en `Compact`.

### 2.3 Puertas de Calidad (Quality Gates)
Antes de aprobar cualquier fase o *pull request*:
1. `flutter analyze` → **0 issues**.
2. `flutter test` → **100 % tests en verde**.
3. `dart format --output=none --set-exit-if-changed lib test` → formato limpio.
4. Verificación manual/widget de Modo Profesional (oculta gato), contraste inverso (Light/Dark/System) y modo offline sin permisos de red.
