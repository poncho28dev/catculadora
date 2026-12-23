# Catculadora

Aplicación de calculadora moderna y profesional para Android construida con **Flutter** y **Dart**, con estética minimalista-kawaii de gatos, **sin anuncios ni suscripciones** (modelo freemium con actualización única opcional **Catculadora Pro**) y cálculos **100 % offline**.

## Temas e Identidad Visual (Material 3)
- **Claro (`Light`):** Paleta pastel cálido/crema (`#FFF3E2`, `#FFE2BC`, acento accesible `#8A4B0E`, tecla `=` `#E99B4D`, texto `#2D241E`).
- **Oscuro (`Dark`):** Paleta oscura/AMOLED lavanda (`#16151C`, `#23212D`, acento accesible `#C2A8F5`, texto `#F4F0FF`).
- **Sistema (`System`):** Sincroniza el brillo con Android y aplica automáticamente la **paleta dinámica Material You** del fondo de pantalla en Android 12+ (con *fallback* a las paletas oficiales en versiones anteriores).
- **Mascota interactiva independiente del tema:** 6 pelajes seleccionables libremente (`Negro` gratis; `Blanco`, `Naranja`, `Gris`, `Siamés` y `Calicó` en Pro con vista previa interactiva), renderizados en SVG ligero con microanimaciones nativas (`flutter_animate`) para sus 5 estados emocionales, más **Modo Profesional** para ocultarla por completo.

## Módulos Principales (Feature-First + Clean Architecture)
- `lib/core/l10n/`: Internacionalización en 5 idiomas (`es`, `en`, `pt`, `fr`, `ja`) con selector manual en Ajustes y soporte nativo `locales_config.xml`.
- `lib/core/math_engine/`: Motor matemático 100 % Dart puro con aritmética exacta `Rational`/`Decimal` (`0.1 + 0.2 = 0.3`, `(1 ÷ 3) × 3 = 1`), encadenamiento exacto transparente mediante `variables`, parser PEMDAS, multiplicación implícita, funciones científicas e inversas `INV` (`sin⁻¹`, `cos⁻¹`, `tan⁻¹`) en `DEG`/`RAD` sin redondeo prematuro, raíz cuadrada `BigInt` de 32 dígitos, porcentajes relativos inteligentes y errores sellados.
- `lib/core/theme/`: Material 3 (`Claro`, `Oscuro` y `Sistema` con Material You), `CatThemeExtension`, contraste WCAG AA y tipografía 100 % offline empaquetada en `assets/google_fonts/` (`Nunito` + `JetBrains Mono` con `FontFeature.tabularFigures()`).
- `lib/core/platform/`: `Edge-to-Edge`, `HapticFeedback`, audio offline con `AudioPool` (interruptores separados para sonido de teclas y sonido del gato, con 4 estilos de teclas en `assets/audio/`: `key_tap.wav`, `key_tap_soft.wav`, `key_tap_mechanical.wav`, `key_tap_marimba.wav`, `equals_chime.wav`, `cat_purr.wav`, `error_soft.wav`), orientación y canales nativos Android (`screen_awake`, `external_link`, `system_palette`).
- `lib/core/responsive/`: Diseño 100 % responsive con `LayoutBuilder` (`Compact < 600dp`, `Medium 600–840dp`, `Expanded > 840dp` y altura compacta horizontal).
- `lib/features/calculator/`: Calculadora Básica (teclado 5×4 con `AC`, paréntesis inteligente `( )`, `%`, `.`, `0`, `⌫` y `=`) y Científica `3×4` con tecla **`INV`** (`sin⁻¹`, `cos⁻¹`, `tan⁻¹`, `x²`, `eˣ`, `10ˣ`), vista previa en vivo, encadenamiento exacto transparente, auto-encapsulado de bases negativas (`x²`, `x^y`, `!`), **notas rápidas gratuitas** tras `=`, copia rápida y barra de memoria (`MC`, `MR`, `M+`, `M−`).
- `lib/features/cat_companion/`: Mascota interactiva desacoplada por bus de eventos reactivo (`catReactionBusProvider`), renderizada en SVG vectorial ligero dentro de `RepaintBoundary`.
- `lib/features/history/`: Historial local en SQLite v5 con carga progresiva de 50 registros por página y **notas gratuitas** (creación, edición y borrado desde pantalla principal o historial), búsqueda instantánea por expresión/resultado/nota, persistencia del valor `Rational` y su procedencia para reutilización sin pérdida de precisión y protección contra lecturas obsoletas tras borrado.
- `lib/features/onboarding/`: Bienvenida inicial en 3 pasos (personalización 100 % gratuita), recorrido *spotlight* de 4 pasos (incluyendo notas y copia rápida) y **Guía interactiva de memoria** (5 pasos + práctica libre).
- `lib/features/pro/`: Modelo Freemium de pago único vitalicio (**Catculadora Pro**, `productId: catculadora_pro`) sobre Google Play Billing (`in_app_purchase` + `in_app_purchase_android`), con **vista previa interactiva en vivo** (`ProPreviewBanner`), validación local offline de recibos, confirmación `BillingResponse.ok`, sincronización al iniciar/reanudar y botón Restaurar compras.
- `lib/features/settings/`: Menú principal con banner Pro y 4 subpantallas dedicadas (Mascota y Color con control individual y en conjunto de estados reactivos, Apariencia y Pantalla con selector manual de 5 idiomas y bloqueo de rotación, Sonido y Vibración con interruptores independientes para teclas/gato y 4 estilos de sonido de teclas, Cálculo y Formato con 5 estilos de separador de miles/decimal), mantener pantalla encendida y acceso externo a la política de privacidad.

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
- Sitio oficial: https://bitforgeapps.com/catculadora/privacy/
- Respaldo / redirección (v1.0.0): https://poncho28dev.github.io/catculadora/

## Comandos de Verificación
```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze --no-fatal-infos
flutter test
```
