# AGENTS.md — Reglas de Gobernanza e Ingeniería de Catculador

Este documento define las reglas obligatorias de arquitectura, diseño UI/UX, motor matemático, calidad de código y pruebas para **Catculador**. Todo código, refactorización o contribución (humana o asistida por agentes) debe cumplir estrictamente con estas directrices.

---

## 1. Identidad del Producto y Restricciones No Negociables

1. **100 % Gratuito y Sin Monetización:** Prohibido agregar SDKs de anuncios, pagos in-app, suscripciones, muros de pago, enlaces promocionales o telemetría/analítica.
2. **100 % Offline:** La aplicación no requiere ni debe solicitar acceso a internet.
   - No declarar `android.permission.INTERNET` en `AndroidManifest.xml` (salvo el permiso inyectado automáticamente por Flutter en modo `debug` para hot reload).
   - Empaquetar las fuentes (`Nunito` y `JetBrains Mono`) localmente y configurar `GoogleFonts.config.allowRuntimeFetching = false` en el arranque de la app.
3. **Plataforma Objetivo:** Android moderno con soporte obligatorio para **Edge-to-Edge**, **Predictive Back Gesture** y **HapticFeedback**.
4. **Principio de Contraste Inverso (Mascota ↔ Tema):**
   - Tema activo **Claro (`Light`)** → **Gato Negro** sobre paleta crema/pastel cálido (`#FFF3E2`, `#FFE2BC`, acento `#E99B4D`, texto `#2D241E`).
   - Tema activo **Oscuro (`Dark`)** → **Gato Blanco** sobre paleta oscura/AMOLED (`#16151C`, `#23212D`, acento `#9674CC`, texto `#F4F0FF`).
   - En modo `System`, el contraste inverso se resuelve dinámicamente según el brillo efectivo de la plataforma (`MediaQuery.platformBrightnessOf` / `Theme.of(context).brightness`).

---

## 2. Arquitectura Obligatoria (Feature-First + Clean Architecture)

### 2.1 Estructura de Carpetas en `lib/`

```text
lib/
├── main.dart
├── app/
│   ├── app.dart                  # MaterialApp, temas, rutas y shell adaptativo
│   └── router.dart               # Navegación declarativa con soporte Predictive Back
├── core/
│   ├── math_engine/              # Motor matemático Dart puro (SIN imports de Flutter)
│   ├── responsive/               # Breakpoints, WindowSizeClass y layouts adaptativos
│   ├── theme/                    # Material 3 Light/Dark/System, ThemeExtensions, tipografía
│   └── platform/                 # Háptica, audio offline, Edge-to-Edge, ciclo de vida
└── features/
    ├── calculator/
    │   ├── domain/               # Entidades, contratos de repositorio, casos de uso
    │   ├── data/                 # Implementaciones de almacenamiento de memoria/estado
    │   └── presentation/         # Controllers/Notifiers, pantallas y widgets
    ├── cat_companion/
    │   ├── domain/               # Estados emocionales, eventos reactivos, lógica de inactividad
    │   ├── data/                 # Carga de assets Rive/SVG y caché local
    │   └── presentation/         # CatAvatarWidget (Rive + fallback SVG) y controlador
    ├── converter/
    │   ├── domain/               # Categorías, unidades, factores exactos con Decimal
    │   ├── data/                 # Catálogo estático offline y persistencia de últimas unidades
    │   └── presentation/         # UI del conversor y teclado reutilizable
    ├── history/
    │   ├── domain/               # HistoryEntry, filtros de búsqueda, contrato HistoryRepository
    │   ├── data/                 # Persistencia local (SQLite / almacenamiento local)
    │   └── presentation/         # Lista/panel de historial, buscador y reutilización
    └── settings/
        ├── domain/               # AppSettings (tema, modo profesional, sonido, háptica)
        ├── data/                 # SharedPreferences repository
        └── presentation/         # Pantalla de ajustes
```

### 2.2 Reglas de Dependencias Entre Capas

1. **`domain/` es puro:** Solo puede importar Dart estándar, `core/math_engine` y paquetes puros de dominio (como `decimal`). **Nunca** importa `package:flutter/material.dart`, `data/` ni `presentation/`.
2. **`data/` implementa `domain/`:** Depende de `domain/` y de servicios de infraestructura (`shared_preferences`, `sqflite`, `audioplayers`). Nunca importa `presentation/`.
3. **`presentation/` consume `domain/`:** Las vistas (*Widgets*) son reactivas y ligeras; **nunca** ejecutan parsing matemático, consultas SQL ni llamadas directas a `SharedPreferences`.
4. **Aislamiento entre features:**
   - Una feature **no** importa archivos internos (`data/` o `presentation/` privados) de otra feature.
   - `cat_companion` está **estrictamente desacoplado** de `calculator` y `math_engine`: la calculadora emite eventos de dominio inmutables (ej. `CalculationSucceeded`, `CalculationFailed`, `UserInteraction`) y `cat_companion` los observa de forma asíncrona sin bloquear jamás el hilo de cálculo.
5. **Independencia total de `core/math_engine`:** Ningún archivo en `lib/core/math_engine/` puede importar `package:flutter/*`. Debe ejecutarse con `dart test` sin requerir el motor gráfico de Flutter.

---

## 3. Reglas del Motor Matemático

1. **Exactitud Decimal:** Toda operación aritmética básica (`+`, `−`, `×`, `÷`, `%`, potencias enteras pequeñas, memoria y conversiones de unidades) debe usar el paquete `decimal` (`Decimal` / `Rational`). Queda prohibido evaluar `0.1 + 0.2` con `double` nativo.
2. **Precedencia PEMDAS Completa:** Paréntesis → Funciones unarias y postfijas (`sin`, `cos`, `tan`, `ln`, `log`, `√`, `!`) → Potenciación (`^`, asociativa a la derecha) → Multiplicación/División (incluyendo multiplicación implícita como `2π`, `2(3+4)`) → Suma/Resta.
3. **Resiliencia ante Errores:** Ninguna entrada del usuario puede lanzar una excepción no controlada hacia la UI. Toda evaluación devuelve un tipo sellado (`MathResult`: `MathSuccess` | `MathError`).
4. **Ángulos Notables:** En modo `DEG`, normalizar valores trigonométricos exactos (`sin(180°) = 0`, `cos(90°) = 0`, `tan(45°) = 1`) y detectar asíntotas (`tan(90° + 180°k)` → error de dominio).
5. **Límites de Seguridad:** Acotar factorial (`0 <= n <= 170`, solo enteros no negativos) y exponentes extremos para impedir bloqueos del hilo principal o desbordamientos (`OverflowError`).

---

## 4. Reglas de UI/UX, Responsive y Rendimiento

1. **Cero Tamaños Fijos en Layouts:**
   - **Prohibido** fijar alturas/anchuras absolutas en botones de teclado, paneles o displays (`height: 70`, `width: 360`) que puedan producir `RenderFlex overflowed`.
   - Usar `LayoutBuilder` con los breakpoints definidos en `core/responsive`:
     - `Compact`: `maxWidth < 600dp`
     - `Medium`: `600dp <= maxWidth <= 840dp`
     - `Expanded`: `maxWidth > 840dp`
   - También contemplar altura reducida (`maxHeight < 480dp`) para teléfonos en horizontal (*Landscape*), activando automáticamente el layout de dos paneles.
   - **No usar `OrientationBuilder` ni detectar tipo de hardware** para decidir el layout estructural; basarse siempre en las restricciones (`BoxConstraints`) reales de la ventana.
   - **No bloquear orientación** en `AndroidManifest.xml` ni con `SystemChrome.setPreferredOrientations`.
2. **Tipografía Numérica Obligatoria:**
   - Todo número mostrado en display, expresión, vista previa en vivo, historial y conversor debe usar `JetBrains Mono` con `fontFeatures: const [FontFeature.tabularFigures()]`.
   - La interfaz general usa `Nunito`.
3. **Rendimiento de la Mascota:**
   - El cálculo matemático y el refresco del display tienen prioridad absoluta (`< 16 ms` por pulsación).
   - Las animaciones Rive o fallback SVG deben encapsularse en un `RepaintBoundary` y escuchar únicamente el estado de la mascota (no reconstruirse en cada dígito si el estado emocional no cambió).
4. **Modo Profesional:**
   - Cuando el usuario activa el Modo Profesional en `settings`, la mascota y los elementos decorativos kawaii deben ocultarse limpiamente redistribuyendo el espacio al display y teclado sin dejar huecos vacíos.
5. **Accesibilidad:**
   - Área táctil mínima de `48 x 48 dp` en botones interactivos (adaptable si la altura es extremadamente compacta, pero priorizando accesibilidad).
   - Etiquetas `Semantics` claras en operadores (`÷` → "Dividir", `DEL` → "Borrar", mascota → estado emocional y acción táctil).
   - Contraste mínimo WCAG AA (`4.5:1` en texto normal, `3:1` en texto grande e iconos).

---

## 5. Estándares de Calidad de Código (Dart / Flutter)

1. **Null-Safety Estricto y Análisis Endurecido:**
   - `analysis_options.yaml` debe activar `strict-casts: true`, `strict-inference: true`, `strict-raw-types: true` y reglas de estilo estrictas (`prefer_const_constructors`, `always_declare_return_types`, `unawaited_futures`, `avoid_dynamic_calls`, etc.).
   - `flutter analyze` debe finalizar con **0 errores, 0 warnings y 0 infos** antes de considerar cualquier tarea terminada.
2. **Inmutabilidad:** Todos los modelos de dominio y estados de presentación deben ser inmutables (`final` fields, `const` constructors cuando sea posible, `copyWith`, igualdad por valor).
3. **Pruebas Obligatorias:**
   - `core/math_engine`: cobertura de pruebas unitarias cercana al 100 % (casos felices, precisión decimal, precedencia, científica `DEG`/`RAD`, errores y límites).
   - Temas y Contraste Inverso: pruebas de verificación de paleta y resolución `Light -> BlackCat` / `Dark -> WhiteCat`.
   - Widgets clave: pruebas en múltiples tamaños de pantalla (`360x640`, `412x915`, `800x360` landscape, `840x1180` tablet) validando **cero errores de overflow**.
4. **Prohibido Simular Éxito:** Nunca marcar una tarea como completada sin ejecutar y verificar la salida real de `flutter analyze` y `flutter test`.
