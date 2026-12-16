# DESIGN_SYSTEM.md — Identidad Visual, Temas y Diseño Responsive

## 1. Filosofía Estética: Minimalista-Kawaii Profesional

Catculador busca el equilibrio exacto entre **calidez entrañable** y **claridad ergonómica de instrumento de precisión**:
- Superficies limpias con bordes suavemente redondeados (`16dp`–`24dp` en contenedores, teclas orgánicas tipo *squircle* / cápsula suave).
- Jerarquía cromática clara entre dígitos, operadores, acciones destructivas (`AC`/`DEL`) y acción primaria (`=`).
- Sin ruido visual innecesario, sin degradados chillones ni bordes recargados.
- **Modo Profesional:** elimina la mascota y cualquier acento kawaii (orejitas/huellas sutiles) manteniendo intacta la armonía de colores, tipografía y ergonomía.

---

## 2. Principio de Contraste Inverso (Tema ↔ Mascota)

El sistema de temas se construye sobre **Material 3** (`useMaterial3: true`) soportando tres preferencias del usuario: `ThemeMode.system`, `ThemeMode.light` y `ThemeMode.dark`.

| Preferencia / Brillo Efectivo | Tema Material 3 | Mascota Activa (`CatAppearance`) | Propósito Visual |
| :--- | :--- | :--- | :--- |
| `Light` (o `System` en día) | Paleta Crema / Pastel Cálido | **Gato Negro** (`blackCat`) | Silueta oscura de alto contraste sobre fondo crema cálido. |
| `Dark` (o `System` en noche) | Paleta Oscura / AMOLED | **Gato Blanco** (`whiteCat`) | Silueta clara luminosa y amable sobre fondo nocturno profundo. |

### Resolución en Código (`CatThemeExtension`)
Una `ThemeExtension<CatThemeExtension>` adjunta al `ThemeData` expone de forma tipada:
- `CatAppearance catAppearance` (`blackCat` en Light, `whiteCat` en Dark)
- Colores semánticos específicos del teclado (`digitKeySurface`, `operatorKeySurface`, `actionKeySurface`, `equalsKeySurface`, `scientificKeySurface`, `displaySurface`)
- Colores de la mascota para el fallback SVG (`catFurColor`, `catInnerEarColor`, `catEyeColor`, `catBlushColor`, `catAccentColor`)

De este modo, ningún widget pregunta manualmente por `ThemeMode`; simplemente lee `context.catTheme` y obtiene el tema y la mascota coherentes incluso cuando `ThemeMode.system` cambia en tiempo real desde los ajustes de Android.

---

## 3. Paletas de Color y Tokens Semánticos

### 3.1 Tema Claro — Pastel Cálido (Mascota: Gato Negro)

| Token | Hex | Uso |
| :--- | :--- | :--- |
| `surface` (Fondo base) | `#FFF3E2` | Fondo general de la aplicación |
| `surfaceContainer` (Superficie) | `#FFE2BC` | Teclas numéricas, tarjetas de historial, contenedor del display |
| `surfaceContainerHigh` | `#F7D2A3` | Teclas de operadores y barra científica |
| `surfaceContainerLowest` | `#FFF9F0` | Campos de búsqueda y tarjetas elevadas sutiles |
| `primary` (Acento) | `#E99B4D` | Botón `=`, estado activo `DEG/RAD`, indicadores seleccionados |
| `onPrimary` | `#2D241E` | Texto/iconos sobre acento cálido (contraste verificado > 7:1) |
| `onSurface` (Texto principal) | `#2D241E` | Display numérico, dígitos, títulos |
| `onSurfaceVariant` (Texto secundario) | `#6E5A4B` | Expresión secundaria, vista previa, marcas de tiempo |
| `error` | `#C84B4B` | Mensajes de error matemático y botón `AC` (tono suave en contenedor `#FADCD9`) |
| **Gato Negro (Fallback SVG)** | Pelaje `#241E1B` · Ojos `#F6C667` · Interior orejas `#F2B5A7` | Contraste nítido sobre `#FFF3E2` |

### 3.2 Tema Oscuro — Nocturno / AMOLED (Mascota: Gato Blanco)

| Token | Hex | Uso |
| :--- | :--- | :--- |
| `surface` (Fondo base) | `#16151C` | Fondo general nocturno profundo |
| `surfaceContainer` (Superficie) | `#23212D` | Teclas numéricas, tarjetas de historial, display |
| `surfaceContainerHigh` | `#2E2B3B` | Teclas de operadores y barra científica |
| `surfaceContainerLowest` | `#0E0D12` | Contenedores profundos AMOLED para máximo contraste |
| `primary` (Acento) | `#9674CC` | Botón `=`, estado activo `DEG/RAD`, indicadores seleccionados |
| `onPrimary` | `#16151C` / `#FFFFFF` | Texto de alto contraste sobre `#9674CC` (`#16151C` ofrece > 5.2:1; si se usa texto blanco, oscurecer fondo de botón a `#7C58B8` para mantener >= 4.5:1) |
| `onSurface` (Texto principal) | `#F4F0FF` | Display numérico, dígitos, títulos |
| `onSurfaceVariant` (Texto secundario) | `#B4ABC9` | Expresión secundaria, vista previa, marcas de tiempo |
| `error` | `#F28B82` | Mensajes de error matemático y contenedor suave `#3D2429` |
| **Gato Blanco (Fallback SVG)** | Pelaje `#F4F0FF` · Ojos `#9674CC` · Interior orejas `#E5B8D9` | Contraste limpio y tierno sobre `#16151C` |

---

## 4. Sistema Tipográfico (100 % Offline)

| Rol | Familia | Pesos | Configuración Especial |
| :--- | :--- | :--- | :--- |
| **Interfaz general** | `Nunito` | Regular (400), SemiBold (600), Bold (700) | Etiquetas de botones textuales (`AC`, `sin`, `DEG`), encabezados, ajustes, historial descriptivo. |
| **Números y expresiones** | `JetBrains Mono` | Medium (500), SemiBold (600), Bold (700) | **Obligatorio:** `fontFeatures: [FontFeature.tabularFigures()]` para evitar saltos horizontales al teclear o ver resultados en tiempo real. |

- Los archivos `.ttf` se incluyen en `assets/fonts/` y se registran en `pubspec.yaml`.
- En `main.dart` se ejecuta `GoogleFonts.config.allowRuntimeFetching = false;` garantizando que nunca haya intentos de descarga HTTP.

---

## 5. Mascota Interactiva (Rive + Fallback SVG)

### 5.1 Contrato de Estados Emocionales (`CatMood`)

| Estado | Disparador | Comportamiento Visual |
| :--- | :--- | :--- |
| `happy` | Estado por defecto / resultado válido normal | Parpadeo suave, movimiento sutil de orejas y cola |
| `confused` | `MathError` (división entre 0, dominio, sintaxis) | Cabeza inclinada, signo `?` discreto, orejas caídas |
| `sleepy` | 35 s de inactividad del usuario | Ojos cerrados, respiración pausada, `zZz` suave |
| `surprised` | Resultado válido con `|valor| >= 1e6` o notación científica | Ojos muy abiertos, pequeña exclamación / salto breve |
| `playful` | Toque directo (*tap*) sobre la mascota | Salto feliz, brillo/corazón sutil, respuesta háptica ligera |

### 5.2 Arquitectura Rive + Fallback SVG
- **State Machine esperada para `.riv`:** `CatStateMachine` con inputs:
  - `mood` (`SMIInput<double>` enumerado `0..4`) o triggers dedicados (`triggerPlayful`, `isConfused`, `isSleepy`, `isSurprised`).
  - `isDarkTheme` (`SMIBool`) para conmutar entre piel de Gato Negro (`false`) y Gato Blanco (`true`), o bien dos archivos dedicados (`assets/rive/cat_black.riv`, `assets/rive/cat_white.riv`).
- **Fallback Vectorial SVG:** Mientras los archivos `.riv` definitivos no estén presentes (o si falla su carga), `CatAvatarWidget` renderiza automáticamente un gato vectorial minimalista-kawaii limpio (SVG / `CustomPainter`) que cambia entre **Gato Negro** y **Gato Blanco** y anima sus 5 estados con `flutter_animate`, envuelto en `RepaintBoundary`.

---

## 6. Sistema 100 % Responsive (Sin Tamaños Fijos)

Toda decisión estructural se toma con **`LayoutBuilder`** evaluando `BoxConstraints` reales de la ventana (nunca tamaños fijos ni `OrientationBuilder`).

### 6.1 Breakpoints (`core/responsive/breakpoints.dart`)

| Clase de Ventana | Rango de Ancho (`maxWidth`) | Dispositivos Típicos |
| :--- | :--- | :--- |
| **`Compact`** | `< 600 dp` | Teléfonos en vertical, ventanas divididas estrechas |
| **`Medium`** | `600 dp – 840 dp` | Teléfonos en horizontal, plegables desplegados, tablets pequeñas |
| **`Expanded`** | `> 840 dp` | Tablets grandes en horizontal, modo escritorio Android / Chromebook |

Además, se evalúa `isShortHeight = constraints.maxHeight < 480` para capturar teléfonos compactos en *Landscape* aunque su ancho esté cerca del límite.

### 6.2 Distribución de Pantalla por Contexto

1. **Vertical (`Compact` y `!isShortHeight`):**
   - Cabecera compacta con navegación discreta + selector `Básico/Científico` + **Mascota** (ocultable en Modo Profesional).
   - **Display expansible** (`Flexible` con flex proporcional ~25–30 % del alto disponible, escalado automático del texto principal para que nunca desborde).
   - **Fila de memoria** (`MC`, `MR`, `M+`, `M−`) y, si está activo el modo científico, **barra/rejilla científica colapsable animada** con `AnimatedSize`.
   - **Teclado principal proporcional** (`Expanded` con filas `Expanded` y columnas `Expanded` usando `Flex`, respetando padding relativo y áreas táctiles `>= 48dp`).

2. **Horizontal / Plegables / Tablets (`Medium`, `Expanded` o `isShortHeight`):**
   - **Distribución de Dos Paneles (`Row`):**
     - **Panel Izquierdo (42 %–48 % del ancho):** Mascota (tamaño proporcional) + Display de expresión y resultado + pestaña/panel contextual inferior (alterna entre **Teclas Científicas** e **Historial Rápido** sin tapar el teclado).
     - **Panel Derecho (52 %–58 % del ancho):** Fila de memoria + Teclado numérico/operadores principal proporcional con `ConstrainedBox` máximo razonable para evitar botones excesivamente estirados en tablets gigantes.

### 6.3 Edge-to-Edge y Zonas Seguras
- Uso estricto de `SafeArea` selectivo (dejando que el fondo del `Scaffold` se extienda detrás de la barra de estado y la barra de gestos de Android, aplicando `MediaQuery.paddingOf(context)` solo al contenido interactivo).
- Iconos de barra de estado y navegación sincronizados automáticamente con el brillo efectivo del tema (`Brightness.dark` en tema claro, `Brightness.light` en tema oscuro).
