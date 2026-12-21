# PRD — Catculadora (Product Requirements Document)

## 1. Visión y Propósito del Producto

**Catculadora** es una aplicación nativa de calculadora para Android construida con Flutter y Dart que combina la precisión y fluidez de una calculadora moderna profesional con una estética **minimalista-kawaii de gatos**. Su objetivo es ofrecer una herramienta diaria confiable, rápida, accesible y visualmente cuidada, **sin anuncios ni suscripciones** (modelo **Freemium de pago único vitalicio** con **Catculadora Pro**) y de cálculo **100 % offline**.

---

## 2. Principios Rectores

| Principio | Descripción |
| :--- | :--- |
| **Precisión sin concesiones** | Aritmética exacta con `Rational`/`Decimal` en pasos intermedios (`0.1 + 0.2 = 0.3`, `(1 ÷ 3) × 3 = 1`) y evaluación segura ante cualquier expresión. |
| **Kawaii con criterio profesional** | Estética cuidada con 6 pelajes de gato seleccionables; además incluye **Modo Profesional** para ocultar la mascota y las decoraciones en entornos formales o exámenes. |
| **Temas adaptables + Material You** | Paletas oficiales **Claro** (pastel cálido) y **Oscuro** (AMOLED lavanda), además de modo **Sistema** que adopta la paleta dinámica del sistema operativo en Android 12+. |
| **Velocidad instantánea** | Las animaciones vectoriales de la mascota jamás bloquean, retrasan ni interfieren con la pulsación de teclas o el cálculo. |
| **Adaptabilidad total** | Diseño 100 % responsive para teléfonos compactos, pantallas grandes, modo horizontal (*Landscape*), plegables y tablets. |
| **Sin anuncios / Sin suscripciones** | Núcleo de cálculo gratuito sin banners; actualización opcional **Catculadora Pro** de pago único vitalicio mediante Google Play Billing. |

---

## 3. Público Objetivo y Casos de Uso

- **Estudiantes (secundaria, universidad):** Cálculos científicos (`sin`, `cos`, `tan`, inversas `INV` `sin⁻¹`/`cos⁻¹`/`tan⁻¹`, `ln`, `log`, `eˣ`, `10ˣ`, `√`, `x²`, `x^y`, `!`, `DEG`/`RAD`), paréntesis inteligentes en teclado básico, e historial local con notas gratuitas para etiquetar y revisar operaciones.
- **Uso diario personal:** Finanzas domésticas, porcentajes relativos inteligentes (`200 + 10% = 220`), funciones de memoria (`MC`, `MR`, `M+`, `M−`) con guía interactiva integrada.
- **Usuarios que valoran la estética y ergonomía:** Tema claro pastel cálido, tema oscuro/AMOLED, paleta dinámica del sistema (Material You), pantalla encendida opcional, respuesta háptica sutil y sonidos offline.

---

## 4. Alcance Funcional (Features)

### 4.1 Calculadora Básica y Científica (`calculator`)

- **Alternancia fluida Básico ↔ Científico:** Botón dedicado en la cabecera del display (`Básica` / `Científica`) o panel contextual lateral en pantallas anchas/horizontales.
- **Teclado Básico (5×4 proporcional):**
  - Fila 1: `AC` (limpiar todo), `( )` (paréntesis inteligente que abre o cierra según el contexto), `%` (porcentaje), `÷`.
  - Fila 2: `7`, `8`, `9`, `×`.
  - Fila 3: `4`, `5`, `6`, `−`.
  - Fila 4: `1`, `2`, `3`, `+`.
  - Fila 5: `.` (separador decimal), `0`, `⌫` (ícono de borrar último token/carácter; pulsación prolongada limpia todo), `=`.
  - **Barra de memoria visible:** `MC` (limpiar memoria), `MR` (recuperar conservando el valor `Rational` y su procedencia), `M+` (sumar), `M−` (restar), con indicador visual destacado cuando la memoria almacena un valor distinto de `0`.
- **Teclado Científico (cuadrícula `3×4` con tecla `INV`, sin duplicar paréntesis):**
  - Modo normal: `sin`, `cos`, `tan`, `√`, `ln`, `log` (base 10), `x^y` (`^`), `!`, `π`, `e`, selector explícito **`DEG` / `RAD`** y tecla **`INV`**.
  - Modo inverso (`INV` activo): `sin⁻¹`, `cos⁻¹`, `tan⁻¹`, `x²`, `eˣ`, `10ˣ` (conservando `x^y`, `!`, `π`, `e`, `DEG`/`RAD` e `INV`).
- **Display Inteligente:**
  - Expresión editable con desplazamiento horizontal fluido y tipografía monoespaciada tabular (`JetBrains Mono`).
  - **Vista previa en vivo:** muestra el resultado parcial exacto en tiempo real mientras la expresión sea evaluable.
  - **Encadenamiento exacto transparente y seguridad de signos:** al pulsar `=`, el resultado se consolida, se registra en el historial local SQLite conservando su valor `Rational` y su procedencia (`exact`/`symbolic`/`approximate`) y permite encadenar la siguiente operación sin pérdida de precisión (`1 ÷ 3 =` → `× 3 = 1`, `√(2) =` → `x² = 2`), protege la precisión ante doble `=`, agrupa el último operando en pulsaciones consecutivas de `x²` (incluyendo `sin⁻¹`/`cos⁻¹`/`tan⁻¹`, conservando asociatividad a la derecha en `^` manual) y envuelve automáticamente bases negativas al aplicar `x²`, `x^y` o `!`.
  - **Notas rápidas gratuitas tras `=`:** tras evaluar una operación, aparece un botón discreto en el display para añadir, editar o eliminar una nota breve, que se muestra directamente en el display y se sincroniza con el historial.
  - **Copia rápida:** pulsación prolongada sobre el display para copiar el resultado al portapapeles con confirmación discreta.

### 4.2 Mascota Interactiva Desacoplada (`cat_companion`)

- **6 Pelajes Seleccionables Libremente (independientes del tema activo):**
  - `Negro`, `Blanco`, `Naranja`, `Gris`, `Siamés` y `Calicó`.
- **Estados Emocionales Reactivos (`CatMood`):**
  - `happy` (Feliz / Reposo activo): estado base y al completar cálculos normales.
  - `confused` (Confundido): al ocurrir un error matemático (división por cero, dominio inválido, sintaxis incompleta, desbordamiento).
  - `sleepy` (Dormido): tras período de inactividad (35 segundos sin interacción).
  - `surprised` (Sorprendido): al obtener resultados de gran magnitud (`|resultado| >= 1,000,000`).
  - `playful` (Juguetón): al tocar/acariciar al gato en pantalla (con respuesta háptica ligera y sonido suave opcional).
- **Renderizado Vectorial Ligero:** 100 % SVG vectorial nativo con microanimaciones (`flutter_animate`) aisladas en `RepaintBoundary` (sin binarios pesados de terceros).
- **Modo Profesional:** Al activarlo, la mascota y las decoraciones kawaii se ocultan completamente y se suspende el temporizador de inactividad.

### 4.3 Historial Persistente Local (`history`)

- Guardado automático en base de datos local SQLite (esquema v5) al evaluar con `=`.
- Cada entrada almacena: expresión original (`expression`), resultado formateado (`result`), unidad angular (`angle_unit`: `DEG`/`RAD`), valor `Rational` interno (`exact_numerator` / `exact_denominator`), procedencia matemática (`precision_kind`: `exact`/`symbolic`/`approximate`, más `root_numerator` / `root_denominator` para radicandos simbólicos `±√q`), **nota opcional gratuita** (`note`, hasta 120 grafemas completos con `package:characters`), copia normalizada para búsqueda (`note_search`) y fecha/hora (`created_at`).
- **Paginación progresiva:** carga en páginas de **50 registros** mediante scroll infinito (sin límite fijo de 500 entradas), con protección contra llamadas concurrentes o lecturas obsoletas.
- **Notas gratuitas bidireccionales:** pueden añadirse, editarse o eliminarse tanto desde el display tras `=` como desde cualquier tarjeta en Historial (`HistoryNoteDialog`), son visibles en el panel rápido de historial, se desvinculan automáticamente del display al borrar/vaciar el registro y muestran un aviso (`SnackBar`) si falla el guardado.
- **Búsqueda literal instantánea:** busca en expresión, resultado o nota mediante `instr(...)` (tratando `%` y `_` como caracteres literales) e insensible a mayúsculas/tildes Unicode.
- **Reutilización directa sin pérdida de precisión:** tocar una entrada inserta su resultado (inyectando el valor `Rational` interno y su procedencia `origin`; las filas migradas previas a v5 se tratan como aproximadas) o restaura la expresión en la calculadora.
- **Borrado confiable y privado:** eliminar una entrada individual o vaciar todo el historial con confirmación; las lecturas en curso nunca restauran datos ya eliminados.

### 4.4 Onboarding y Guías Interactivas (`onboarding`)

- **Guía de bienvenida inicial (3 pasos):** se muestra en el primer arranque; permite acariciar al gato (paso 1), conocer las funciones clave con un ejemplo visual de operación con nota (paso 2) y personalizar opciones 100 % gratuitas en vivo —Tema, sonido de teclas, sonido del gato con prueba en vivo y Modo Profesional— sin opciones bloqueadas (paso 3). Puede omitirse y repetirse desde Ajustes.
- **Recorrido de funciones (*Spotlight Tour*):** en la primera entrada a la calculadora resalta los **4 elementos clave** (mascota interactiva, alternancia Básica/Científica, display con resultado en vivo, copia y notas, y barra de memoria). Repetible desde Ajustes.
- **Guía interactiva de memoria (`MC`, `MR`, `M+`, `M−`):** simulador práctico accesible desde Ajustes con 5 pasos guiados sobre un escenario cotidiano de gastos + modo de práctica libre.

### 4.5 Configuración (`settings`)

Organizada en un menú principal limpio con **4 subpantallas dedicadas** (todas con soporte de *Predictive Back*):
1. **Mascota y Color:** selección de los 6 pelajes de gato, guía visual con imagen y descripción breve de los 5 estados emocionales (con interruptores para desactivar los estados reactivos individualmente o en conjunto), y conmutador de **Modo Profesional**.
2. **Apariencia y Pantalla:** selector de tema (`Sistema` con paleta dinámica Material You en Android 12+, `Claro` crema cálido, `Oscuro` AMOLED lavanda), **selector manual de idioma** (`Sistema`, `Español`, `English`, `Português`, `Français`, `日本語`), **Mantener pantalla encendida** y **Permitir girar la pantalla** (rotación libre o fijar en vertical).
3. **Sonido y Vibración:** activar/desactivar vibración háptica, **interruptores separados para sonido de teclas y sonido del gato** y selector de 4 estilos de sonido de teclas 100 % offline (`Clásico`, `Suave`, `Mecánico`, `Marimba`).
4. **Cálculo y Formato:** unidad angular por defecto (`DEG`/`RAD`) y 5 estilos configurables de separador de miles y decimal (`1,234.56`, `1.234,56`, `1 234.56`, `1 234,56`, `1234.56`).

Además incluye accesos directos para volver a ver la guía de bienvenida, repetir el recorrido de funciones, abrir la guía interactiva de memoria y consultar la **Política de privacidad** en el navegador externo (`https://poncho28dev.github.io/catculadora/`).

### 4.6 Modelo Freemium de Pago Único (**Catculadora Pro** — `catculadora_pro`)

- **Incluido gratis:** calculadora Básica y Científica completa (`Rational`/`Decimal` + `INV`), paréntesis `( )`, memoria (`MC/MR/M+/M−`), **Gato negro**, temas Claro/Oscuro/Sistema (Material You), 5 idiomas con selector manual, rotación de pantalla, Modo Profesional, sonido clásico de teclas y sonido del gato independientes, **historial local ilimitado con búsqueda y notas gratuitas** y todas las guías interactivas.
- **Vista previa interactiva antes de comprar:** las 5 funciones Pro pueden probarse en vivo dentro de Ajustes mediante un banner contextual (`ProPreviewBanner`) antes de confirmar la compra.
- **Desbloqueado para siempre con Catculadora Pro (pago único vitalicio vía Google Play Billing, con validación local offline de recibos, confirmación `BillingResponse.ok`, sincronización al iniciar/reanudar, caché offline local, botón Restaurar compras e insignia `PRO` desbloqueada junto a la marca bicolor `Cat`+`culadora` en cabecera):**
  1. **5 pelajes extra:** `Blanco`, `Naranja`, `Gris`, `Siamés` y `Calicó`.
  2. **Control de estados del gato** (activar/desactivar estados reactivos individualmente o en conjunto).
  3. **Estilos personalizables de sonido de teclas:** `Suave`, `Mecánico` y `Marimba` (además de `Clásico`), 100 % offline.
  4. **5 estilos de separador de miles y decimal** configurables.
  5. **Mantener pantalla encendida** (`FLAG_KEEP_SCREEN_ON`).

---

## 5. Requisitos No Funcionales

- **Rendimiento:** Arranque frío rápido; latencia por evaluación matemática `< 1 ms` típica (`< 16 ms` garantizado); 60/120 fps estables en transiciones.
- **Offline Estricto y Privacidad Local:** Funcionalidad 100 % idéntica en Modo Avión; cero permiso `INTERNET` en producción; `android:allowBackup="false"` con reglas explícitas que excluyen copias en la nube y transferencias de dispositivo.
- **Accesibilidad:** Soporte de TalkBack (`Semantics`), escalado de fuente del sistema (probado hasta `2.0x` con verificaciones `meetsGuideline` de contraste WCAG AA y áreas táctiles) sin desbordamientos.
- **Android Moderno:** Soporte nativo para `Edge-to-Edge`, *Predictive Back Gesture* (Android 14+), Material You (Android 12+), Splash Screen nativo coherente con el ícono, rotación libre y modo multi-ventana/plegable.

---

## 6. Fuera de Alcance (Non-Goals)

- Sincronización en la nube, cuentas de usuario o copias de seguridad remotas.
- Conversor de unidades o divisas (retirado para mantener foco estricto en la calculadora).
- Gráficos 2D/3D avanzados o álgebra simbólica (CAS) en la versión v1.0.
- Anuncios, suscripciones recurrentes, analíticas o rastreadores de terceros.
