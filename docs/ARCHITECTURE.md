# ARCHITECTURE.md — Arquitectura de Software de Catculador

## 1. Enfoque Arquitectónico

Catculador utiliza **Feature-First + Clean Architecture** combinada con gestión de estado reactiva y desacoplada mediante **Riverpod** (`flutter_riverpod`, usando `Notifier` / `AsyncNotifier` sin dependencia obligatoria de generación de código para mantener compilaciones rápidas y trazables).

```mermaid
flowchart TD
    UI["Presentation Layer (Widgets + Notifiers)"] --> Domain["Domain Layer (Entities, UseCases, Repository Contracts)"]
    Data["Data Layer (Repositories Impl, SQLite, SharedPrefs, Asset Loaders)"] --> Domain
    UI -.->|DI via Riverpod Providers| Data
    Domain --> CoreMath["Core: math_engine (Pure Dart + Decimal)"]
    UI --> CoreTheme["Core: theme & responsive & platform"]
```

---

## 2. Estructura Detallada del Proyecto

```text
catculador/
├── AGENTS.md
├── pubspec.yaml
├── analysis_options.yaml
├── assets/
│   ├── fonts/                     # Nunito y JetBrains Mono empaquetadas offline
│   ├── rive/                      # Futuros archivos .riv del gato (black/white o state machine único)
│   ├── svg/                       # Fallback vectorial SVG limpio (gato negro y gato blanco)
│   └── audio/                     # Efectos de sonido ligeros 100% offline (.wav/.ogg)
├── docs/
│   ├── PRD.md
│   ├── ARCHITECTURE.md
│   ├── DESIGN_SYSTEM.md
│   ├── MATH_ENGINE_SPEC.md
│   └── ANDROID_AND_TESTING.md
├── lib/
│   ├── main.dart
│   ├── app/
│   │   ├── app.dart               # CatculadorApp (ProviderScope, MaterialApp, temas)
│   │   └── app_shell.dart         # Navegación adaptativa (BottomBar / NavigationRail + PopScope)
│   ├── core/
│   │   ├── math_engine/
│   │   │   ├── math_engine.dart   # Barrel export público del motor
│   │   │   ├── models/
│   │   │   │   ├── angle_unit.dart
│   │   │   │   ├── math_error.dart
│   │   │   │   ├── math_result.dart
│   │   │   │   └── token.dart
│   │   │   ├── parser/
│   │   │   │   ├── lexer.dart
│   │   │   │   ├── ast_node.dart
│   │   │   │   └── recursive_descent_parser.dart
│   │   │   ├── evaluator/
│   │   │   │   ├── ast_evaluator.dart
│   │   │   │   └── number_formatter.dart
│   │   │   └── math_engine_service.dart
│   │   ├── responsive/
│   │   │   ├── breakpoints.dart   # Compact (<600), Medium (600-840), Expanded (>840)
│   │   │   ├── window_metrics.dart
│   │   │   └── adaptive_scaffold_layout.dart
│   │   ├── theme/
│   │   │   ├── app_theme.dart     # ThemeData Light & Dark sobre Material 3
│   │   │   ├── app_colors.dart    # Paletas pastel crema y AMOLED oscuro
│   │   │   ├── app_typography.dart# Nunito + JetBrains Mono (tabularFigures)
│   │   │   ├── cat_theme_extension.dart # ThemeExtension con CatAppearance (contraste inverso)
│   │   │   └── theme_providers.dart
│   │   └── platform/
│   │       ├── haptic_service.dart
│   │       ├── sound_service.dart
│   │       └── system_ui_config.dart # Edge-to-Edge y estilos de barras del sistema
│   └── features/
│       ├── calculator/
│       │   ├── domain/
│       │   │   ├── entities/      # CalculatorMode, CalculatorState, MemoryState
│       │   │   └── usecases/      # EvaluateExpressionUseCase, FormatDisplayUseCase
│       │   ├── data/
│       │   │   └── repositories/  # Persistencia ligera de último modo/ángulo/memoria
│       │   └── presentation/
│       │       ├── providers/     # CalculatorController (Notifier)
│       │       ├── screens/       # CalculatorScreen (Portrait / Two-Pane adaptativo)
│       │       └── widgets/       # DisplayPanel, KeypadGrid, ScientificBar, MemoryRow
│       ├── cat_companion/
│       │   ├── domain/
│       │   │   ├── entities/      # CatMood, CatAppearance, CatReactionEvent
│       │   │   └── services/      # CatMoodPolicy (reglas puras de transición de estado)
│       │   ├── data/
│       │   │   └── cat_asset_registry.dart # Resolución .riv con fallback a SVG
│       │   └── presentation/
│       │       ├── providers/     # CatCompanionController (escucha eventos y timer de sueño)
│       │       └── widgets/       # CatAvatarWidget, RiveCatView, SvgFallbackCatView
│       ├── converter/
│       │   ├── domain/
│       │   │   ├── entities/      # UnitCategory, MeasurementUnit, ConversionResult
│       │   │   └── usecases/      # ConvertUnitsUseCase (exacto con Decimal)
│       │   ├── data/
│       │   │   └── unit_catalog.dart
│       │   └── presentation/
│       │       ├── providers/
│       │       ├── screens/
│       │       └── widgets/
│       ├── history/
│       │   ├── domain/
│       │   │   ├── entities/      # HistoryEntry
│       │   │   └── repositories/  # HistoryRepository (contrato)
│       │   ├── data/
│       │   │   ├── history_database.dart # SQLite local (sqflite)
│       │   │   └── history_repository_impl.dart
│       │   └── presentation/
│       │       ├── providers/
│       │       ├── screens/
│       │       └── widgets/
│       └── settings/
│           ├── domain/
│           │   ├── entities/      # AppSettings, AppThemePreference
│           │   └── repositories/  # SettingsRepository (contrato)
│           ├── data/
│           │   └── settings_repository_impl.dart # SharedPreferences
│           └── presentation/
│               ├── providers/
│               └── screens/
└── test/
    ├── core/
    │   ├── math_engine/           # Batería exhaustiva de Unit Tests
    │   ├── theme/                 # Tests de Contraste Inverso y tokens
    │   └── responsive/            # Tests de breakpoints
    └── features/
        ├── calculator/
        ├── cat_companion/
        ├── converter/
        ├── history/
        └── settings/
```

---

## 3. Desacoplamiento Crítico: Calculadora ↔ Mascota

Uno de los pilares de la arquitectura es que **`cat_companion` nunca bloquea ni acopla al motor matemático**.

```mermaid
sequenceDiagram
    participant User
    participant CalcCtrl as CalculatorController
    participant Engine as MathEngine (Pure Dart)
    participant Bus as CatEventBus (Broadcast Stream)
    participant CatCtrl as CatCompanionController
    participant View as CatAvatarWidget (RepaintBoundary)

    User->>CalcCtrl: Pulsa "="
    CalcCtrl->>Engine: evaluate(expr, angleUnit)
    Engine-->>CalcCtrl: MathSuccess / MathError (< 2 ms)
    CalcCtrl->>CalcCtrl: Actualiza estado del display inmediatamente
    CalcCtrl-->>Bus: emit(CalculationSucceeded / CalculationFailed) [fire-and-forget]
    Bus-->>CatCtrl: Procesa evento de forma asíncrona
    CatCtrl->>View: Actualiza CatMood (happy / surprised / confused)
```

### Garantías del Flujo
1. `CalculatorController` no importa widgets de Rive ni SVG. Solo emite un `CatReactionEvent` ligero sobre un bus reactivo (`StreamController.broadcast` encapsulado en un provider).
2. Si el **Modo Profesional** está activo, `CatCompanionController` suspende timers de inactividad y la UI no monta el árbol de `CatAvatarWidget` (cero consumo de CPU/GPU).
3. El display y el teclado escuchan `calculatorControllerProvider` con selectores granulares; los cambios de humor de la mascota jamás disparan rebuilds del teclado ni del display.

---

## 4. Estrategia de Gestión de Estado e Inyección de Dependencias

- **Estado síncrono de alta frecuencia (Calculadora, Conversor, Mascota):** `NotifierProvider` de Riverpod con clases de estado inmutables.
- **Estado persistente asíncrono (Settings, History):** `AsyncNotifierProvider` inicializado de forma limpia con valores por defecto inmediatos para evitar parpadeos de tema al abrir la app (pre-carga de `SharedPreferences` en `main()` antes de `runApp`, inyectado vía `ProviderScope.overrides`).
- **Servicios de plataforma (`HapticService`, `SoundService`):** Inyectados mediante providers con interfaces abstractas, permitiendo *fakes/mocks* triviales en pruebas unitarias y de widgets.

---

## 5. Estrategia de Persistencia 100 % Offline

| Dato | Tecnología | Motivo |
| :--- | :--- | :--- |
| Preferencias (`tema`, `modo profesional`, `sonido`, `háptica`, `DEG/RAD`) | `shared_preferences` | Lectura síncrona/ultra-rápida en arranque para evitar *flash* de tema incorrecto. |
| Historial de cálculos con búsqueda | `sqflite` + `path` | Consultas indexadas (`LIKE`), orden cronológico estable, borrado selectivo y tolerancia a miles de registros sin serializar JSON gigantes en cada cálculo. |
| Memoria de calculadora (`MC/MR/M+/M-`) | Estado en memoria + opcional persistencia en `shared_preferences` | Conserva el valor acumulado incluso si Android recicla el proceso en segundo plano. |

---

## 6. Navegación y Predictive Back

- En `Compact` (`< 600dp`), navegación de nivel superior entre **Calculadora**, **Conversor**, **Historial** y **Ajustes** (accesibles desde barra superior minimalista o navegación inferior discreta que no robe altura al teclado; se prioriza acceso directo desde barra superior compacta para maximizar el espacio del teclado de la calculadora).
- En `Medium` / `Expanded`, el historial puede desplegarse como panel lateral persistente en el layout de dos paneles, y el cambio de sección usa `NavigationRail` compacto.
- Todas las rutas secundarias y hojas modales soportan **Predictive Back Gesture** de Android 14+ mediante `PopScope` y transiciones nativas de Material 3 (`PredictiveBackPageTransitionsBuilder`).
