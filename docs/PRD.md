# PRD — Catculador (Product Requirements Document)

## 1. Visión y Propósito del Producto

**Catculador** es una aplicación nativa de calculadora para Android construida con Flutter que combina la precisión y fluidez de una calculadora moderna profesional con una estética **minimalista-kawaii de gatos**. Su objetivo es ofrecer una herramienta diaria confiable, rápida, accesible y visualmente encantadora, **100 % gratuita** (sin anuncios, suscripciones ni compras integradas) y **100 % offline** (privacidad total, sin permisos de red).

---

## 2. Principios Rectores

| Principio | Descripción |
| :--- | :--- |
| **Precisión sin concesiones** | Aritmética decimal exacta (`0.1 + 0.2 = 0.3`) y evaluación segura ante cualquier expresión. |
| **Kawaii con criterio profesional** | Estética cuidada y minimalista; además incluye **Modo Profesional** para ocultar la mascota y adornos en entornos formales o exámenes. |
| **Principio de Contraste Inverso** | La mascota contrasta siempre con el tema activo: **Gato Negro** en modo Claro, **Gato Blanco** en modo Oscuro. |
| **Velocidad instantánea** | Las animaciones de la mascota jamás bloquean, retrasan ni interfieren con la pulsación de teclas o el cálculo. |
| **Adaptabilidad total** | Diseño 100 % responsive para teléfonos compactos, pantallas grandes, modo horizontal (*Landscape*), plegables y tablets. |
| **Cero fricción / Cero monetización** | Sin pantallas de registro, sin red, sin banners, sin funciones bloqueadas. |

---

## 3. Público Objetivo y Casos de Uso

- **Estudiantes (secundaria, universidad):** Cálculos científicos (`sin`, `cos`, `tan`, `ln`, `log`, `√`, `x^y`, `!`, `DEG`/`RAD`), historial para revisar pasos y conversor de unidades.
- **Uso diario personal:** Finanzas domésticas, porcentajes, memoria (`MC`, `MR`, `M+`, `M−`), conversiones rápidas de cocina/peso/temperatura/datos.
- **Usuarios que valoran la estética y ergonomía:** Tema claro cálido pastel o tema oscuro/AMOLED cómodo para la vista nocturna, respuesta háptica sutil y sonidos opcionales.

---

## 4. Alcance Funcional (Features)

### 4.1 Calculadora Básica y Científica (`calculator`)

- **Alternancia fluida Básico ↔ Científico:** Botón dedicado en cabecera o panel expandible automático en pantallas anchas (`Expanded`).
- **Teclado Básico:**
  - Dígitos `0–9`, `00`, separador decimal `.`.
  - Operadores aritméticos: `÷`, `×`, `−`, `+`, porcentaje `%`, igual `=`.
  - Edición: `AC` (limpiar todo), `DEL` (borrar último token/carácter; pulsación prolongada limpia entrada actual).
  - Memoria persistente en sesión: `MC` (limpiar memoria), `MR` (recuperar), `M+` (sumar resultado), `M−` (restar resultado), con indicador visual cuando la memoria contiene un valor distinto de `0`.
- **Teclado Científico:**
  - Trigonométricas: `sin`, `cos`, `tan` con selector explícito **`DEG` / `RAD`**.
  - Logarítmicas y raíces: `ln`, `log` (base 10), `√`.
  - Potencia y factorial: `x^y` (`^`), `!`.
  - Constantes y agrupación: `π`, `e`, `(`, `)`.
- **Display Inteligente:**
  - Expresión editable con desplazamiento horizontal fluido y fuente monoespaciada tabular (`JetBrains Mono`).
  - **Vista previa en vivo:** muestra el resultado parcial en tiempo real mientras la expresión sea sintácticamente válida.
  - Al pulsar `=`, el resultado se consolida, se registra en el historial local y permite encadenar la siguiente operación sobre ese resultado.
  - Copiar resultado con pulsación prolongada sobre el display (con confirmación visual discreta).

### 4.2 Mascota Interactiva Desacoplada (`cat_companion`)

- **Contraste Inverso Automático:**
  - Tema Claro efectivo → **Gato Negro**.
  - Tema Oscuro efectivo → **Gato Blanco**.
- **Estados Emocionales Reactivos:**
  - `happy` (Feliz / Reposo activo): estado base y al completar cálculos normales.
  - `confused` (Confundido): al ocurrir un error matemático (división por cero, dominio inválido, sintaxis incompleta).
  - `sleepy` (Dormido): tras período de inactividad configurable (por defecto 35 segundos sin interacción).
  - `surprised` (Sorprendido): al obtener resultados de gran magnitud (`|resultado| >= 1,000,000` o notación científica).
  - `playful` (Juguetón): al tocar/acariciar al gato en pantalla (con respuesta háptica ligera y sonido suave opcional).
- **Tecnología de Renderizado:** Preparado para archivos `.riv` (Rive State Machine) con **fallback vectorial SVG limpio y animado** operativo desde el día 1.
- **Modo Profesional:** Al activarlo, la mascota se oculta completamente y su espacio se reasigna al área de cálculo.

### 4.3 Conversor de Unidades (`converter`)

Conversión bidireccional instantánea usando aritmética `Decimal` exacta en 5 categorías:
1. **Longitud:** mm, cm, m, km, pulgada (in), pie (ft), yarda (yd), milla (mi).
2. **Peso / Masa:** mg, g, kg, tonelada métrica (t), onza (oz), libra (lb).
3. **Temperatura:** Celsius (°C), Fahrenheit (°F), Kelvin (K).
4. **Volumen:** mL, L, cm³, m³, cucharadita (tsp), cucharada (tbsp), taza (cup), onza líquida (fl oz), galón US (gal).
5. **Datos Digitales:** bit (b), Byte (B), KB, MB, GB, TB (base decimal SI) y KiB, MiB, GiB, TiB (base binaria IEC).

Incluye botón de intercambio rápido (*swap* `⇄`) entre unidad origen y destino, y envío del resultado a la calculadora.

### 4.4 Historial Persistente Local (`history`)

- Guardado automático en base de datos local SQLite al evaluar con `=`.
- Cada entrada almacena: expresión original, resultado formateado, valor decimal normalizado, modo angular (`DEG`/`RAD`) y fecha/hora.
- **Búsqueda instantánea** por expresión o resultado.
- **Reutilización directa:** tocar una entrada inserta su resultado o restaura la expresión en la calculadora.
- Acciones de gestión: eliminar entrada individual (deslizar o botón) y vaciar historial completo con diálogo de confirmación.

### 4.5 Configuración (`settings`)

- **Tema visual:** `Sistema`, `Claro` (Gato Negro), `Oscuro` (Gato Blanco).
- **Modo Profesional:** interruptor para ocultar mascota y motivos decorativos kawaii.
- **Sonidos:** activar/desactivar efectos sutiles offline (clic suave, maullido/ronroneo discreto en modo juguetón).
- **Vibración (Háptica):** activar/desactivar retroalimentación táctil diferenciada por tipo de tecla.
- **Preferencias de cálculo:** unidad angular por defecto (`DEG`/`RAD`) y separador de miles en display.

---

## 5. Requisitos No Funcionales

- **Rendimiento:** Arranque frío rápido; latencia por evaluación matemática `< 16 ms`; 60/120 fps estables en transiciones.
- **Offline Estricto:** Funcionalidad 100 % idéntica en Modo Avión.
- **Accesibilidad:** Soporte de TalkBack (`Semantics`), escalado de fuente del sistema sin desbordamientos, contraste WCAG AA.
- **Android Moderno:** Soporte nativo para `Edge-to-Edge`, *Predictive Back Gesture* (Android 14+), rotación libre y modo multi-ventana/plegable.

---

## 6. Fuera de Alcance (Non-Goals)

- Sincronización en la nube, cuentas de usuario o copias de seguridad remotas.
- Conversión de divisas (requeriría tasas de cambio por internet, rompiendo el requisito 100 % offline).
- Gráficos 2D/3D avanzados o álgebra simbólica (CAS) en la versión v1.0.
- Monetización, anuncios, analíticas o enlaces externos comerciales.
