# Catculadora

Aplicación de calculadora moderna y profesional para Android construida con **Flutter** y **Dart**, con estética minimalista-kawaii de gatos, **sin anuncios ni suscripciones** (modelo freemium con actualización única opcional **Catculadora Pro**) y cálculos **100 % offline**.

## Temas e Identidad Visual (Material 3)
- **Claro (`Light`):** Paleta pastel cálido/crema (`#FFF3E2`, `#FFE2BC`, acento `#E99B4D`, texto `#2D241E`).
- **Oscuro (`Dark`):** Paleta oscura/AMOLED lavanda (`#16151C`, `#23212D`, acento `#9674CC`, texto `#F4F0FF`).
- **Sistema (`System`):** Sincroniza el brillo con Android y aplica automáticamente la **paleta dinámica Material You** del fondo de pantalla en Android 12+ (con *fallback* a las paletas oficiales en versiones anteriores).
- **Mascota interactiva independiente del tema:** 6 pelajes seleccionables libremente (`Negro`, `Blanco`, `Naranja`, `Gris`, `Siamés` y `Calicó`), renderizados en SVG ligero con microanimaciones nativas (`flutter_animate`) para sus 5 estados emocionales, más **Modo Profesional** para ocultarla por completo.

## Módulos Principales (Feature-First + Clean Architecture)
- `lib/core/math_engine/`: Motor matemático 100 % Dart puro con aritmética exacta `Rational`/`Decimal` en pasos intermedios (`0.1 + 0.2 = 0.3`, `(1 ÷ 3) × 3 = 1`), parser PEMDAS, multiplicación implícita, funciones científicas `DEG`/`RAD` sin redondeo prematuro, porcentajes relativos inteligentes y errores sellados.
- `lib/core/theme/`: Material 3 (`Claro`, `Oscuro` y `Sistema` con Material You), `CatThemeExtension` y tipografía 100 % offline empaquetada en `assets/google_fonts/` (`Nunito` + `JetBrains Mono` con `FontFeature.tabularFigures()`).
- `lib/core/monetization/`: Modelo Freemium de pago único (`Catculadora Pro`, `productId: catculadora_pro`) sobre Google Play Billing (`in_app_purchase`) con caché offline local y botón de restaurar compras.
- `lib/core/platform/`: `Edge-to-Edge`, `HapticFeedback`, audio offline con `AudioPool` y 4 estilos de sonido de teclas (`assets/audio/`: `key_tap.wav`, `key_tap_soft.wav`, `key_tap_mechanical.wav`, `key_tap_marimba.wav`, `equals_chime.wav`, `cat_purr.wav`, `error_soft.wav`) y canales nativos Android (`screen_awake`, `external_link`, `system_palette`).
- `lib/core/responsive/`: Diseño 100 % responsive con `LayoutBuilder` (`Compact < 600dp`, `Medium 600–840dp`, `Expanded > 840dp` y altura compacta horizontal).
- `lib/features/calculator/`: Calculadora Básica (teclado 5×4 con `AC`, paréntesis inteligente `( )`, `%`, `.`, `0`, `⌫` y `=`) y Científica intercambiable, vista previa en vivo, copia rápida y barra de memoria (`MC`, `MR`, `M+`, `M−`).
- `lib/features/cat_companion/`: Mascota interactiva desacoplada por bus de eventos reactivo, renderizada en SVG vectorial ligero dentro de `RepaintBoundary`.
- `lib/features/history/`: Historial persistente local en SQLite con búsqueda, reutilización directa y protección contra lecturas obsoletas tras borrado.
- `lib/features/onboarding/`: Bienvenida inicial en 3 pasos, recorrido *spotlight* de funciones en el primer uso y **Guía interactiva de memoria** (5 pasos + práctica libre).
- `lib/features/pro/`: Pantalla **Catculadora Pro** y `ProBadge` para desbloquear las 6 funciones Pro de pago único (4 pelajes extra, historial ilimitado + búsqueda, control de estados del gato, 4 estilos de sonido de teclas, 5 formatos numéricos y mantener pantalla encendida).
- `lib/features/settings/`: Menú principal con banner Pro y 4 subpantallas dedicadas (Mascota y Color con control individual y en conjunto de estados reactivos, Apariencia y Pantalla con selector manual de 5 idiomas —ES, EN, PT, FR, JA— y bloqueo de rotación, Sonido y Vibración con estilos de sonido de teclas, Cálculo y Formato), mantener pantalla encendida, 5 estilos de separador de miles/decimal y acceso externo a la política de privacidad.

## Firma Release en Android
1. Copia `android/key.properties.example` a `android/key.properties` (ignorado en Git) y completa las credenciales de tu keystore.
2. Coloca tu archivo `.jks` en la ruta indicada por `storeFile` (los archivos `*.jks` y `*.keystore` también están ignorados en Git).

## Documentación Técnica
- [`docs/PRD.md`](docs/PRD.md) — Requisitos de producto y alcance funcional.
- [`docs/ARCHITECTURE.md`](docs/ARCHITECTURE.md) — Arquitectura Feature-First + Clean Architecture y estructura del proyecto.
- [`docs/DESIGN_SYSTEM.md`](docs/DESIGN_SYSTEM.md) — Paletas oficiales, Material You, pelajes SVG, tipografía offline y diseño responsive.
- [`docs/MATH_ENGINE_SPEC.md`](docs/MATH_ENGINE_SPEC.md) — Gramática PEMDAS, precisión `Rational`/`Decimal` y reglas de formateo.
- [`docs/ANDROID_AND_TESTING.md`](docs/ANDROID_AND_TESTING.md) — Integración Android, canales nativos, privacidad y cobertura de pruebas.

## Política de Privacidad
Publicada en GitHub Pages: https://poncho28dev.github.io/catculadora/

## Comandos de Verificación
```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```
