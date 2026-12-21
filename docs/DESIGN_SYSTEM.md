# DESIGN_SYSTEM.md — Identidad Visual, Temas y Diseño Responsive

## 1. Filosofía Estética: Minimalista-Kawaii Profesional

Catculadora equilibra **calidez entrañable** y **claridad ergonómica de instrumento de precisión**:
- Superficies limpias con bordes suavemente redondeados (`16dp`–`24dp` en contenedores, teclas táctiles limpias sin ruido visual).
- Jerarquía cromática clara entre dígitos, operadores, acciones de borrado (`AC`, `⌫`), barra de memoria (`MC`, `MR`, `M+`, `M−`) y acción primaria (`=`, sin huellas ni adornos que dificulten su lectura).
- Símbolos, dígitos y etiquetas con grosor y escala legibles incluso en pantallas compactas.
- **Modo Profesional:** oculta la mascota y cualquier motivo decorativo kawaii conservando intacta la ergonomía, tipografía y jerarquía cromática.

---

## 2. Sistema de Temas: Paletas Oficiales y Material You del Sistema

Construido sobre **Material 3** (`useMaterial3: true`), con tres opciones en **Ajustes → Apariencia y Pantalla**:

| Preferencia (`AppThemePreference`) | Fuente de Colores | Comportamiento |
| :--- | :--- | :--- |
| **`Claro` (`light`)** | Paleta oficial **Pastel Cálido / Crema** | Mantiene siempre la identidad crema cálido (`#FFF3E2`, `#FFE2BC`, acento accesible `#8A4B0E` y tecla `=` `#E99B4D`). |
| **`Oscuro` (`dark`)** | Paleta oficial **Nocturno / AMOLED Lavanda** | Mantiene siempre la identidad oscura AMOLED (`#16151C`, `#23212D`, acento accesible `#C2A8F5`). |
| **`Sistema` (`system`)** | **Material You (Android 12+)** + brillo del SO | Lee `system_accent1_500`, `system_accent2_500` y `system_accent3_500` desde Android (`MethodChannel`) y genera el `ColorScheme` (`ColorScheme.fromSeed`) y `CatThemeExtension.fromColorScheme` acordes al fondo de pantalla del dispositivo. En Android < 12 (o cuando no hay paleta dinámica disponible), hace *fallback* suave a las paletas oficiales Claro/Oscuro. |

### Resolución en Código (`CatThemeExtension`)
Una `ThemeExtension<CatThemeExtension>` adjunta al `ThemeData` expone los tokens semánticos de la calculadora:
- `displaySurface`, `digitKeySurface`, `operatorKeySurface`, `scientificKeySurface`, `actionKeySurface`, `actionKeyForeground`, `equalsKeySurface`, `equalsKeyForeground`.
- `catAppearance` predeterminada según brillo (`blackCat` en Light, `whiteCat` en Dark) y colores base de referencia (`catFurColor`, `catInnerEarColor`, `catEyeColor`, `catBlushColor`).
- Cuando el tema activo es `Sistema` con Material You disponible, `CatThemeExtension.fromColorScheme(dynamicScheme)` deriva automáticamente cada superficie de tecla (`surfaceContainerLow`, `surfaceContainerHigh`, `secondaryContainer`, `tertiaryContainer`, `primary`) manteniendo legibilidad y contraste.

---

## 3. Paletas Oficiales de Color

### 3.1 Tema Claro — Pastel Cálido

| Token | Hex | Uso |
| :--- | :--- | :--- |
| `surface` (Fondo base) | `#FFF3E2` | Fondo general de la aplicación |
| `surfaceContainer` (Superficie) | `#FFE2BC` | Teclas numéricas, tarjetas de historial, tarjetas de ajustes |
| `surfaceContainerHigh` | `#F7D2A3` | Teclas de operadores (`( )`, `%`, `÷`, `×`, `−`, `+`) |
| `surfaceContainerLowest` | `#FFF9F0` | Contenedor del display y teclas científicas |
| `secondaryContainer` (`lightSelectionContainer`) | `#F0B36B` | Opciones seleccionadas en Ajustes (`SegmentedButton`, `ChoiceChip`, `NavigationRail`, badge *Base*; contraste `8.19:1` con `#2D241E`) |
| `primary` (Acento accesible) | `#8A4B0E` | Botones primarios, prefijo `Cat` en cabecera, texto/iconos de acento, `DEG/RAD` activo y badge Pro (WCAG AA `≥ 4.75:1`) |
| `onPrimary` | `#FFFFFF` | Texto/iconos sobre `primary` (`6.79:1`) |
| `equalsKeySurface` / `equalsKeyForeground` | `#E99B4D` / `#2D241E` | Tecla `=` cálida distintiva (`6.70:1`) |
| `onSurface` (Texto principal) | `#2D241E` | Display numérico, dígitos, títulos |
| `onSurfaceVariant` (Texto secundario) | `#6E5A4B` | Expresión secundaria, vista previa, subtítulos |
| `outline` | `#8C745D` | Bordes de campos y divisores accesibles (`≥ 4.0:1`) |
| `error` / `errorContainer` | `#B33A3A` / `#FADCD9` | Mensajes de error matemático (`5.60:1`) y teclas de acción (`AC`, `⌫`) |

### 3.2 Tema Oscuro — Nocturno / AMOLED Lavanda

| Token | Hex | Uso |
| :--- | :--- | :--- |
| `surface` (Fondo base) | `#16151C` | Fondo general nocturno profundo |
| `surfaceContainer` (Superficie) | `#23212D` | Teclas numéricas, tarjetas de historial, tarjetas de ajustes |
| `surfaceContainerHigh` | `#2E2B3B` | Teclas de operadores (`( )`, `%`, `÷`, `×`, `−`, `+`) |
| `surfaceContainerLowest` | `#0E0D12` | Contenedor del display y teclas científicas |
| `secondaryContainer` (`darkSelectionContainer`) | `#4A3B6E` | Opciones seleccionadas en Ajustes (`SegmentedButton`, `ChoiceChip`, `NavigationRail`, badge *Base*; contraste `8.72:1` con `#F4F0FF`) |
| `primary` (Acento accesible) | `#C2A8F5` | Botón `=`, prefijo `Cat` en cabecera, estado activo `DEG/RAD`, indicadores seleccionados (WCAG AA `≥ 5.5:1`) |
| `onPrimary` | `#16151C` | Texto/iconos de alto contraste sobre acento lavanda (`8.82:1`) |
| `onSurface` (Texto principal) | `#F4F0FF` | Display numérico, dígitos, títulos |
| `onSurfaceVariant` (Texto secundario) | `#B4ABC9` | Expresión secundaria, vista previa, subtítulos |
| `outline` | `#7A7391` | Bordes de campos y divisores accesibles (`≥ 3.5:1`) |
| `error` / `errorContainer` | `#F28B82` / `#3D2429` | Mensajes de error matemático y teclas de acción (`AC`, `⌫`) |

---

## 4. Mascota Interactiva: 6 Pelajes y Renderizado Vectorial SVG

La mascota se elige **libremente** desde **Ajustes → Mascota y Color** de forma independiente al tema visual activo (con `Negro` gratis y vista previa interactiva en vivo para los 5 pelajes Pro).

### 4.1 Catálogo de Pelajes (`CatAppearance` en `CatAssetRegistry`)

| Pelaje | Pelaje (`fur`) | Contorno | Interior Orejas | Ojos | Detalle distintivo |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Negro** (`blackCat`) | `#241E1B` | `#4E433D` | `#F2B5A7` | `#F6C667` | Silueta oscura de alto contraste |
| **Blanco** (`whiteCat`) | `#F4F0FF` | `#B8AED1` | `#E5B8D9` | `#9674CC` | Silueta clara luminosa |
| **Naranja** (`orangeCat`) | `#F09B4B` | `#B86B27` | `#FFD2C2` | `#356E5B` | Rayas atigradas (`#C77226`) |
| **Gris** (`grayCat`) | `#8C92A4` | `#5E6476` | `#F0BAC4` | `#F5C754` | Tono azulado suave |
| **Siamés** (`siameseCat`) | `#F3E4CE` | `#8C7263` | `#C49A8A` | `#4E9CE6` | Orejas y antifaz oscuros (`#5C4338` / `#6B4F43`) |
| **Calicó** (`calicoCat`) | `#FFF7EE` | `#B8A898` | `#F2B5A7` | `#5F9E5B` | Manchas tricolor naranja (`#EC9447`) y café oscuro (`#322925`) |

### 4.2 Estados Emocionales (`CatMood`)

| Estado | Disparador | Expresión y Microanimación (`flutter_animate`) |
| :--- | :--- | :--- |
| `happy` | Estado base / cálculo válido normal | Ojos brillantes, sonrisa suave, entrada con escala sutil |
| `confused` | `MathError` (división entre 0, dominio, sintaxis, desbordamiento) | Cabeza inclinada (`-5°`), guiño `?`, vibración horizontal (`shakeX`) |
| `sleepy` | 35 s de inactividad del usuario | Ojos cerrados, `zZ`, transición suave (`fade`) |
| `surprised` | Resultado válido con `|valor| >= 1,000,000` | Ojos muy abiertos, `!`, pequeño salto vertical (`moveY`) |
| `playful` | Toque/caricia directa sobre el gato | Ojos arqueados felices, corazón, rebote elástico (`scale`) + sonido y háptica |

### 4.3 Implementación Ligera (Sin Rive)
- `CatAvatarWidget` renderiza SVG ligero generado por `CatAssetRegistry.buildFallbackSvg(...)` vía `flutter_svg`, animado con `flutter_animate` y aislado dentro de `RepaintBoundary`.
- En `assets/svg/` se conservan además `cat_black_layered.svg` y `cat_white_layered.svg` (`256 × 256`) como activos vectoriales por capas de referencia.

---

## 5. Sistema Tipográfico (100 % Offline)

| Rol | Familia | Pesos Empaquetados | Configuración Especial |
| :--- | :--- | :--- | :--- |
| **Interfaz general** | `Nunito` | 400, 500, 600, 700, 800 | Cabeceras, botones textuales (`AC`, `sin`, `DEG`), ajustes, guías e historial descriptivo. |
| **Números y expresiones** | `JetBrains Mono` | 500, 600, 700 | **Obligatorio:** `fontFeatures: [FontFeature.tabularFigures()]` para evitar saltos horizontales en el display y las teclas numéricas. |

- Los archivos `.ttf` están empaquetados en `assets/google_fonts/` y declarados en `pubspec.yaml`.
- En `main.dart` se ejecuta `GoogleFonts.config.allowRuntimeFetching = false;` para prohibir descargas HTTP en tiempo de ejecución.

---

## 6. Ícono y Splash Screen Coherentes

- El lanzador (`ic_launcher`) y el **Splash Screen nativo de Android** (`drawable/splash_icon.xml`, `values-v31/styles.xml`, `values-night-v31/styles.xml`) comparten exactamente la paleta crema cálido en claro y oscuro profundo en noche para ofrecer una transición sin cortes hacia la pantalla principal.

---

## 7. Sistema 100 % Responsive (Sin Tamaños Fijos)

Toda decisión estructural se toma con **`LayoutBuilder`** y `WindowMetrics.fromConstraints(constraints)`:

| Clase de Ventana | Rango de Ancho (`maxWidth`) | Dispositivos Típicos |
| :--- | :--- | :--- |
| **`Compact`** | `< 600 dp` | Teléfonos en vertical, ventanas divididas estrechas |
| **`Medium`** | `600 dp – 840 dp` | Teléfonos en horizontal, plegables desplegados, tablets pequeñas |
| **`Expanded`** | `> 840 dp` | Tablets grandes en horizontal, modo escritorio Android / Chromebook |

Además se evalúa `isShortHeight = constraints.maxHeight < 480` para activar el layout de dos paneles en teléfonos compactos en horizontal.

### Distribución por Contexto
1. **Vertical (`Compact` y `!isShortHeight`):**
   - Cabecera limpia con la **mascota interactiva** (ocultable en Modo Profesional) y la marca bicolor **`Cat`+`culadora`** (`Cat` en `primary`, monocroma sobria en Modo Profesional) a la izquierda —seguida de la píldora **`PRO`** desbloqueada cuando el usuario tiene Catculadora Pro activo—, y los botones de navegación (**Historial**, **Ajustes**) a la derecha.
   - Display expansible (`CalculatorDisplayPanel`) cuya fila superior integra el selector `Básica / Científica`, el indicador de memoria `M`, `DEG/RAD`, la expresión completada y el botón contextual de **nota gratuita** tras `=`, además de la línea de nota, escalado fluido y copia rápida por pulsación prolongada.
   - Barra de memoria destacada (`MC`, `MR`, `M+`, `M−`) y, al activar el modo científico, panel científico condicional (`Expanded(flex: 24)`) en cuadrícula `3×4` con tecla **`INV`** (`sin⁻¹`, `cos⁻¹`, `tan⁻¹`, `x²`, `eˣ`, `10ˣ`) y etiquetas con superíndices renderizadas con `_SuperscriptKeyLabel` para compatibilidad con `Nunito`.
   - Teclado básico 5×4 proporcional (`AC ( ) % ÷` … `. 0 ⌫ =`) con áreas táctiles cómodas.
2. **Horizontal / Plegables / Tablets (`Medium`, `Expanded` o `isShortHeight`):**
   - **Dos Paneles (`Row`):** izquierda con mascota + display + pestaña contextual (**Científica** / **Historial rápido**); derecha con barra de memoria + teclado numérico principal acotado proporcionalmente.
   - En `Expanded`, `AppShell` añade un `NavigationRail` lateral para alternar entre **Calculadora**, **Historial** y **Ajustes**.

### Edge-to-Edge y Zonas Seguras
- El fondo del `Scaffold` se extiende detrás de las barras de estado y gestos de Android, mientras `SafeArea` protege los controles interactivos.
- `AnnotatedRegion<SystemUiOverlayStyle>` sincroniza los iconos de la barra del sistema con el brillo efectivo del tema.
