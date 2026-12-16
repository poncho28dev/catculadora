# Catculadora

Aplicación de calculadora moderna y profesional para Android construida con **Flutter** y **Dart**, con estética minimalista-kawaii de gatos, **100 % gratuita** (sin anuncios ni compras integradas) y **100 % offline**.

## Principio de Contraste Inverso
- **Tema Claro (`Light`):** Gato Negro sobre superficies pastel cálidas (`#FFF3E2`, `#FFE2BC`, acento `#E99B4D`, texto `#2D241E`).
- **Tema Oscuro (`Dark`):** Gato Blanco sobre superficies oscuras/AMOLED (`#16151C`, `#23212D`, acento `#9674CC`, texto `#F4F0FF`).
- **Tema Sistema (`System`):** Sincroniza automáticamente paleta y mascota según el brillo activo de Android.

## Módulos Principales (Feature-First + Clean Architecture)
- `lib/core/math_engine/`: Motor matemático 100 % Dart puro con aritmética decimal exacta (`decimal`), parser PEMDAS, funciones científicas `DEG`/`RAD`, porcentajes y errores controlados.
- `lib/core/theme/`: Material 3 (`Light`/`Dark`/`System`), `CatThemeExtension` y tipografía 100 % offline empaquetada en `assets/google_fonts/` (`Nunito` + `JetBrains Mono` con `FontFeature.tabularFigures()`).
- `lib/core/platform/`: Servicios de Edge-to-Edge, `HapticFeedback` y audio offline en `assets/audio/` (`key_tap.wav`, `equals_chime.wav`, `cat_purr.wav`, `error_soft.wav`).
- `lib/core/responsive/`: Sistema 100 % responsive con `LayoutBuilder` (`Compact < 600dp`, `Medium 600–840dp`, `Expanded > 840dp` y altura compacta horizontal).
- `lib/features/calculator/`: Calculadora Básica y Científica intercambiable con vista previa en vivo y memoria (`MC`, `MR`, `M+`, `M−`).
- `lib/features/cat_companion/`: Mascota interactiva desacoplada con 6 colores seleccionables, preparada para Rive (`.riv`) con fallback vectorial SVG animado para los 5 estados emocionales.
- `lib/features/history/`: Historial persistente local en SQLite con búsqueda y reutilización.
- `lib/features/settings/`: Tema, color de gato, Modo Profesional (oculta mascota y decoraciones), mantener pantalla encendida, vibración háptica, sonidos offline y formato de separador de miles/decimal.

## Documentación Técnica
- `AGENTS.md` — Reglas estrictas de arquitectura, UI responsive y calidad.
- `docs/PRD.md`, `docs/ARCHITECTURE.md`, `docs/DESIGN_SYSTEM.md`, `docs/MATH_ENGINE_SPEC.md`, `docs/ANDROID_AND_TESTING.md`, `docs/RIVE_ASSET_GUIDE.md`.

## Comandos de Verificación
```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```
