# ARCHITECTURE.md — Arquitectura de Software de Catculadora

## 1. Enfoque Arquitectónico

Catculadora utiliza **Feature-First + Clean Architecture** combinada con gestión de estado reactiva y desacoplada mediante **Riverpod** (`flutter_riverpod`, usando `Notifier` / `AsyncNotifier` sin generación de código obligatoria para mantener compilaciones rápidas y trazables).

```mermaid
flowchart TD
    UI["Presentation Layer (Widgets + Notifiers)"] --> Domain["Domain Layer (Entities, UseCases, Repository Contracts)"]
    Data["Data Layer (Repositories Impl, SQLite, SharedPrefs, SVG Registry)"] --> Domain
    UI -.->|DI via Riverpod Providers| Data
    Domain --> CoreMath["Core: math_engine (Pure Dart + Rational + Decimal)"]
    UI --> CoreTheme["Core: theme & responsive & platform"]
```

---

## 2. Estructura Actual del Proyecto

```text
catculador/
├── pubspec.yaml
├── analysis_options.yaml
├── README.md
├── android/
│   ├── key.properties.example     # Plantilla sin secretos para firma release
│   └── app/
│       ├── build.gradle.kts       # applicationId com.poncho28dev.catculadora, R8, firma release
│       └── src/main/
│           ├── AndroidManifest.xml # Sin permiso INTERNET, allowBackup=false, Predictive Back
│           ├── kotlin/com/poncho28dev/catculadora/
│           │   └── MainActivity.kt # Edge-to-Edge + 3 MethodChannels nativos
│           └── res/
│               ├── drawable/splash_icon.xml
│               ├── values-v31/ & values-night-v31/ # Splash Screen nativo Android 12+
│               └── xml/           # backup_rules.xml, data_extraction_rules.xml y locales_config.xml
├── assets/
│   ├── google_fonts/              # Nunito (400-800) y JetBrains Mono (500-700) offline
│   ├── svg/                       # cat_black_layered.svg y cat_white_layered.svg (referencia)
│   └── audio/                     # 7 WAV offline: key_tap (+ soft, mechanical, marimba),
│                                  # equals_chime, cat_purr y error_soft
├── docs/
│   ├── PRD.md
│   ├── ARCHITECTURE.md
│   ├── DESIGN_SYSTEM.md
│   ├── MATH_ENGINE_SPEC.md
│   └── ANDROID_AND_TESTING.md
├── store/
│   ├── PLAY_STORE_LISTING.md
│   ├── privacy_policy.html
│   ├── icon_512x512.png
│   ├── feature_graphic_1024x500.png
│   ├── feature_graphics/          # 5 gráficos de funciones 1024×500 (es, en, pt, fr, ja)
│   └── capturas/                  # 40 capturas Play Store (8 × 5 idiomas: es, en, pt, fr, ja)
├── lib/
│   ├── main.dart                  # Pre-carga SharedPreferences + SystemDynamicPalette + Edge-to-Edge
│   ├── app/
│   │   ├── app.dart               # CatculadorApp (temas, Material You en vivo, onboarding gate)
│   │   └── app_shell.dart         # Navegación adaptativa (3 destinos: Calculadora, Historial, Ajustes)
│   ├── core/
│   │   ├── l10n/                  # Extensiones context.l10n y mapeo de entidades de dominio
│   │   ├── math_engine/           # 100 % Dart puro (0 imports de Flutter)
│   │   │   ├── math_engine.dart
│   │   │   ├── math_engine_service.dart
│   │   │   ├── models/            # angle_unit, math_error, math_precision, math_result, token
│   │   │   ├── parser/            # input_normalizer, lexer, implicit_multiplication_pass, ast_node, recursive_descent_parser
│   │   │   └── evaluator/         # ast_evaluator (Rational + Decimal), number_formatter
│   │   ├── platform/
│   │   │   ├── platform.dart
│   │   │   ├── platform_providers.dart
│   │   │   ├── haptic_service.dart
│   │   │   ├── key_sound_style.dart # 4 estilos de sonido de teclas 100 % offline
│   │   │   ├── sound_service.dart # OfflineSoundService con AudioPool (SoundPool + MediaPlayer)
│   │   │   ├── screen_awake_service.dart   # MethodChannel FLAG_KEEP_SCREEN_ON
│   │   │   ├── screen_orientation_service.dart # SystemChrome.setPreferredOrientations
│   │   │   ├── external_link_service.dart  # MethodChannel Intent.ACTION_VIEW (https)
│   │   │   ├── system_palette_service.dart # MethodChannel Material You (Android 12+)
│   │   │   └── system_ui_config.dart       # Edge-to-Edge y SystemUiOverlayStyle
│   │   ├── responsive/
│   │   │   ├── responsive.dart
│   │   │   ├── breakpoints.dart   # Compact (<600), Medium (600-840), Expanded (>840)
│   │   │   └── window_metrics.dart
│   │   └── theme/
│   │       ├── theme.dart
│   │       ├── app_colors.dart    # Paletas oficiales pastel crema y AMOLED lavanda
│   │       ├── app_theme.dart     # ThemeData Light/Dark + soporte SystemDynamicPalette
│   │       ├── app_theme_preference.dart
│   │       ├── app_typography.dart# Nunito + JetBrains Mono (tabularFigures)
│   │       ├── cat_appearance.dart# 6 pelajes seleccionables (Dart puro)
│   │       ├── cat_theme_extension.dart
│   │       └── theme_providers.dart
│   └── features/
│       ├── calculator/
│       │   ├── calculator.dart
│       │   ├── domain/
│       │   │   ├── entities/      # calculator_mode, calculator_state
│       │   │   └── usecases/      # format_display_number_usecase
│       │   └── presentation/
│       │       ├── providers/     # calculator_controller
│       │       ├── screens/       # calculator_screen (Portrait / Two-Pane + FeatureTour)
│       │       └── widgets/       # calculator_header, calculator_display_panel, memory_bar,
│       │                          # basic_keypad, scientific_keypad, calculator_key_button,
│       │                          # quick_history_panel
│       ├── cat_companion/
│       │   ├── cat_companion.dart
│       │   ├── domain/
│       │   │   ├── entities/      # cat_mood
│       │   │   └── services/      # cat_mood_policy
│       │   ├── data/
│       │   │   └── cat_asset_registry.dart # Generador SVG de 6 pelajes × 5 estados
│       │   └── presentation/
│       │       ├── providers/     # cat_companion_providers (bus reactivo + timer inactividad)
│       │       └── widgets/       # cat_avatar_widget (RepaintBoundary + SVG + flutter_animate),
│       │                          # kawaii_paw_mark
│       ├── history/
│       │   ├── history.dart
│       │   ├── domain/
│       │   │   ├── entities/      # history_entry (expresión, resultado, Rational, procedencia, nota)
│       │   │   └── repositories/  # history_repository
│       │   ├── data/
│       │   │   ├── history_database.dart # SQLite local v5 (exact_*, precision_kind, root_*, note, note_search)
│       │   │   └── history_repository_impl.dart
│       │   └── presentation/
│       │       ├── providers/     # history_providers (protección anti-lecturas obsoletas)
│       │       ├── screens/       # history_screen
│       │       └── widgets/       # history_note_dialog (crear/editar/borrar notas gratuitas)
│       ├── onboarding/
│       │   ├── onboarding.dart
│       │   ├── domain/entities/   # onboarding_step, feature_tour_step (4 pasos), memory_guide_step
│       │   └── presentation/
│       │       ├── screens/       # onboarding_screen, memory_guide_screen
│       │       └── widgets/       # onboarding_welcome_hero, onboarding_features_preview,
│       │                          # onboarding_personalize_panel, onboarding_page_indicator,
│       │                          # calculator_feature_tour_overlay, feature_tour_components,
│       │                          # memory_guide_widgets
│       ├── pro/
│       │   ├── pro.dart
│       │   ├── domain/            # pro_policy (reglas puras Freemium / Catculadora Pro)
│       │   ├── data/              # pro_billing_service (Google Play Billing + validación local offline)
│       │   └── presentation/
│       │       ├── providers/     # pro_providers (ProPurchaseController)
│       │       ├── screens/       # pro_upgrade_screen
│       │       └── widgets/       # pro_badge, pro_preview_banner (vista previa interactiva)
│       └── settings/
│           ├── settings.dart
│           ├── domain/
│           │   ├── entities/      # app_settings, app_language_preference, number_grouping_style
│           │   └── repositories/  # settings_repository
│           ├── data/
│           │   └── settings_repository_impl.dart # SharedPreferences
│           └── presentation/
│               ├── providers/     # settings_providers
│               └── screens/       # settings_screen + 4 subpantallas dedicadas
│                                  # (cat_companion, appearance, audio_haptics, calculation)
│   ├── l10n/                      # Archivos ARB (es, en, pt, fr, ja) y clases generadas
└── test/                          # 25 archivos de pruebas (152 tests totales)
    ├── widget_test.dart
    ├── core/
    │   ├── a11y/                  # a11y_guidelines_test (meetsGuideline WCAG + TextScaler 2.0x)
    │   ├── l10n/                  # localization_test
    │   ├── math_engine/           # math_engine_service_test, precision_test, numerical_limits_test
    │   ├── platform/              # lifecycle_audio_offline_test, offline_audio_assets_test, sound_service_test
    │   ├── responsive/            # window_metrics_test
    │   └── theme/                 # offline_font_assets_test, theme_inverse_contrast_test
    └── features/
        ├── calculator/            # calculator_controller_test, calculator_screen_responsive_test
        ├── cat_companion/         # cat_companion_test, cat_layered_svg_assets_test
        ├── history/               # history_feature_test, history_privacy_test, history_sqlite_test
        ├── onboarding/            # onboarding_screen_test, feature_tour_test, memory_guide_test
        ├── pro/                   # pro_freemium_test, pro_billing_validation_test
        └── settings/              # settings_screen_test
```

---

## 3. Desacoplamiento Crítico: Calculadora ↔ Mascota

Uno de los pilares de la arquitectura es que **`cat_companion` nunca bloquea ni acopla al motor matemático**.

```mermaid
sequenceDiagram
    participant User
    participant CalcCtrl as CalculatorController
    participant Engine as MathEngine (Pure Dart)
    participant Bus as CatReactionBus (Broadcast Stream)
    participant CatCtrl as CatCompanionController
    participant View as CatAvatarWidget (RepaintBoundary)

    User->>CalcCtrl: Pulsa "="
    CalcCtrl->>Engine: evaluate(expr, angleUnit, variables)
    Engine-->>CalcCtrl: MathSuccess / MathError (< 1 ms)
    CalcCtrl->>CalcCtrl: Actualiza estado del display inmediatamente
    CalcCtrl-->>Bus: emit(CalculationSucceeded / CalculationFailed) [fire-and-forget]
    Bus-->>CatCtrl: Procesa evento de forma asíncrona
    CatCtrl->>View: Actualiza CatMood (happy / surprised / confused)
```

### Garantías del Flujo
1. `CalculatorController` no importa widgets vectoriales ni animaciones. Solo emite un `CatReactionEvent` ligero sobre un bus reactivo (`StreamController.broadcast` encapsulado en `catReactionBusProvider`).
2. Si el **Modo Profesional** está activo, `CatCompanionController` suspende los temporizadores de inactividad y la UI no monta `CatAvatarWidget` (cero consumo de CPU/GPU).
3. El display y el teclado escuchan `calculatorControllerProvider` con selectores granulares; los cambios de humor de la mascota jamás disparan rebuilds del teclado ni del display.

---

## 4. Gestión de Estado, Precarga e Inyección de Dependencias

- **Precarga síncrona antes de `runApp` (`lib/main.dart`):** se inicializan `SharedPreferences` y `PlatformSystemPaletteService().loadPalette()` antes de montar `CatculadorApp`, inyectándolos mediante `ProviderScope.overrides` para eliminar cualquier parpadeo de tema o paleta dinámica en el arranque.
- **Ciclo de vida en `lib/app/app.dart`:** `CatculadorApp` implementa `WidgetsBindingObserver`; al arrancar inicializa `proPurchaseControllerProvider`, y en `AppLifecycleState.resumed` refresca `systemDynamicPaletteProvider` (reflejando cambios de fondo de pantalla Material You en Android 12+) y re-sincroniza silenciosamente las compras Pro pendientes con Google Play.
- **Estado síncrono de alta frecuencia (Calculadora, Mascota, Ajustes):** `NotifierProvider` de Riverpod con clases de estado inmutables.
- **Estado persistente asíncrono (Historial):** `AsyncNotifierProvider` con protección de versión/generación en `HistoryController` para garantizar que lecturas SQLite retrasadas o fallidas nunca sobrescriban un borrado individual ni un vaciado completo.
- **Servicios de plataforma (`HapticService`, `SoundService`, `ScreenAwakeService`, `ExternalLinkService`, `SystemPaletteService`):** declarados tras interfaces abstractas inyectadas por Riverpod, lo que facilita *fakes/mocks* limpios en pruebas.

---

## 5. Estrategia de Persistencia 100 % Offline

| Dato | Tecnología | Motivo |
| :--- | :--- | :--- |
| Preferencias (`tema`, `idioma`, `pelaje del gato`, `estados desactivados`, `modo profesional`, `rotación`, `pantalla encendida`, `sonido teclas`, `estilo teclas`, `sonido gato`, `háptica`, `DEG/RAD`, `formato numérico`, `onboarding`, `tour`, `estado local Pro`) | `shared_preferences` | Lectura instantánea en el arranque sin parpadeo visual y acceso offline al estado de Catculadora Pro. |
| Historial de cálculos v5 (expresión, resultado, `DEG/RAD`, `exact_*`, `precision_kind`, `root_*`, `note`, `note_search`, fecha) con paginación y búsqueda literal | `sqflite` + `path` | Paginación de 50 registros, búsqueda literal con `instr(...)` (incluyendo `%`, `_` y tildes Unicode), reutilización con `Rational` y procedencia (`exact`/`symbolic`/`approximate`) y borrado individual/total confiable. |
| Privacidad de almacenamiento en Android | `allowBackup="false"`, `backup_rules.xml`, `data_extraction_rules.xml` | Impide que el historial o las preferencias salgan del dispositivo por respaldo en la nube o transferencia. |

---

## 6. Navegación y Predictive Back

- **Destinos de nivel superior (3):** `Calculadora`, `Historial` y `Ajustes`.
- En **`Compact` (`< 600 dp`) y `Medium` (`600–840 dp`):** `CalculatorScreen` es la raíz con botones en cabecera para abrir `HistoryScreen` y `SettingsScreen` como rutas completas, sin robar altura vertical al teclado.
- En **`Expanded` (`> 840 dp`):** `AppShell` presenta un `NavigationRail` lateral compacto con los 3 destinos.
- En **Ajustes:** menú principal limpio que navega a 4 subpantallas dedicadas (`Mascota y Color`, `Apariencia y Pantalla`, `Sonido y Vibración`, `Cálculo y Formato`), además de `OnboardingScreen` (modo replay) y `MemoryGuideScreen`.
- Todas las pantallas secundarias usan `PopScope` y transiciones nativas `PredictiveBackPageTransitionsBuilder` en Android 14+.
