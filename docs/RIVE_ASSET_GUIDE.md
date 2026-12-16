# Guía de Importación y Exportación de Mascotas Rive (`.riv`)

Esta guía describe paso a paso cómo convertir los SVG por capas incluidos en `assets/svg/` en los archivos animados **`assets/rive/cat_black.riv`** y **`assets/rive/cat_white.riv`** usando **Rive Editor** (gratuito en https://rive.app), de modo que funcionen *plug-and-play* en **Catculador** sin modificar código Dart.

---

## 1. Archivos SVG por Capas Incluidos

| Archivo | Tema Activo | Mascota (Contraste Inverso) |
| :--- | :--- | :--- |
| `assets/svg/cat_black_layered.svg` | Claro (`Light`) | **Gato Negro** (`#241E1B`, ojos `#F6C667`, orejas `#F2B5A7`) |
| `assets/svg/cat_white_layered.svg` | Oscuro (`Dark`) | **Gato Blanco** (`#F4F0FF`, ojos `#9674CC`, orejas `#E5B8D9`) |

> Ambos archivos comparten **exactamente los mismos IDs de capas y coordenadas (`256 × 256`)**, por lo que puedes animar primero `cat_black_layered.svg`, duplicar tu archivo `.rev` en Rive y reemplazar los colores para generar `cat_white.riv` en pocos minutos.

### Jerarquía de Capas Importada
```text
cat_root
├── tail                  # Cola detrás del cuerpo (pivote sugerido: x=174, y=198)
├── body                  # Torso, pancita y patitas
├── head_group            # Cabeza (pivote sugerido: x=128, y=126)
│   ├── ear_left          # Pivote sugerido: x=74, y=94
│   ├── ear_right         # Pivote sugerido: x=182, y=94
│   ├── head_base
│   ├── cheeks
│   ├── whiskers_left / whiskers_right
│   ├── nose
│   ├── eyes_happy        # Visible por defecto (opacity=1)
│   ├── eyes_confused     # opacity=0
│   ├── eyes_sleepy       # opacity=0
│   ├── eyes_surprised    # opacity=0
│   ├── eyes_playful      # opacity=0
│   └── mouth_happy / mouth_confused / mouth_surprised
└── badges                # Insignias vectoriales puras (sin <text>)
    ├── badge_heart       # Para playful
    ├── badge_exclamation # Para surprised
    ├── badge_question    # Para confused
    └── badge_zzz         # Para sleepy
```

---

## 2. Contrato de la Máquina de Estados (`CatStateMachine`)

El widget [cat_avatar_widget.dart](../lib/features/cat_companion/presentation/widgets/cat_avatar_widget.dart) carga automáticamente los archivos `.riv` desde `assets/rive/` y controla la animación con este contrato exacto:

- **Nombre de la State Machine:** `CatStateMachine`
- **Enlace moderno (Rive 0.14 Data Binding — ViewModel por defecto del Artboard):**
  - Propiedad numérica requerida: **`mood`** (*Number*, rango `0..4`)
  - Propiedad opcional: **`pet`** (*Trigger*, se dispara cuando `mood == 4`)

| Valor de `mood` | Estado en Dart (`CatMood`) | Disparador en Catculador | Animación Recomendada |
| :---: | :--- | :--- | :--- |
| **`0`** | `CatMood.happy` | Reposo / cálculo válido normal | `eyes_happy` + `mouth_happy` visibles; parpadeo suave cada 3–4 s, balanceo leve de `tail` y `ear_left`/`ear_right`. |
| **`1`** | `CatMood.confused` | Error matemático (`÷ 0`, dominio, sintaxis) | `eyes_confused` + `mouth_confused` + `badge_question` visibles; rotar `head_group` `-8°` con ligero temblor. |
| **`2`** | `CatMood.sleepy` | 35 s de inactividad | `eyes_sleepy` + `badge_zzz` visibles; respiración lenta (escala `Y` de `body` 1.00 → 1.03) y `badge_zzz` flotando hacia arriba. |
| **`3`** | `CatMood.surprised` | Resultado grande (`\|valor\| >= 1e6`) | `eyes_surprised` + `mouth_surprised` + `badge_exclamation` visibles; salto corto en `Y` (`-8 px`) y orejas alertas. |
| **`4`** | `CatMood.playful` | Toque/caricia directa sobre el gato | `eyes_playful` + `mouth_happy` + `badge_heart` visibles; rebote elástico y corazón ascendiendo con fade-out. |

*(Opcional)* También puedes añadir un input tipo *Trigger* llamado `pet` si deseas disparar una capa de partículas adicional al tocar la mascota; Catculador ya emite el cambio `mood = 4` y dispara el trigger `pet` si existe.

---

## 3. Paso a Paso en Rive Editor

1. Abre https://rive.app y crea un archivo nuevo con un **Artboard de `256 × 256`**.
2. Arrastra **`assets/svg/cat_black_layered.svg`** dentro del Artboard (Rive conservará todos los grupos e IDs).
3. Cambia a pestaña **Animate** y crea **5 Timelines** (en *Loop* para `happy` y `sleepy`; *One-Shot* o *Loop* suave para `confused`, `surprised` y `playful`):
   - `happy`: `eyes_happy = 100%`, `mouth_happy = 100%`, resto de ojos/bocas/badges `= 0%`.
   - `confused`: `eyes_confused = 100%`, `mouth_confused = 100%`, `badge_question = 100%`.
   - `sleepy`: `eyes_sleepy = 100%`, `mouth_happy = 100%`, `badge_zzz = 100%`.
   - `surprised`: `eyes_surprised = 100%`, `mouth_surprised = 100%`, `badge_exclamation = 100%`.
   - `playful`: `eyes_playful = 100%`, `mouth_happy = 100%`, `badge_heart = 100%`.
4. Renombra la State Machine a **`CatStateMachine`**.
5. En el panel **Data / ViewModel** del Artboard (Data Binding de Rive), crea una propiedad *Number* llamada exactamente **`mood`** con valor inicial `0` (y opcionalmente un *Trigger* llamado `pet`), y asígnalo como ViewModel por defecto del Artboard.
6. Conecta **`Any State`** hacia cada una de las 5 timelines con duración de mezcla (*Duration*) `180 ms` y la condición correspondiente:
   - `Any State → happy` cuando `mood == 0`
   - `Any State → confused` cuando `mood == 1`
   - `Any State → sleepy` cuando `mood == 2`
   - `Any State → surprised` cuando `mood == 3`
   - `Any State → playful` cuando `mood == 4`
7. Exporta el archivo (**Download → For newest runtime `.riv`**) como:
   - `assets/rive/cat_black.riv`
8. Repite (o duplica el archivo `.rev` aplicando los colores de `cat_white_layered.svg`) y exporta:
   - `assets/rive/cat_white.riv`

---

## 4. Activación Automática en Catculador

Una vez colocados `assets/rive/cat_black.riv` y `assets/rive/cat_white.riv` en `assets/rive/`:
- No necesitas cambiar ninguna línea de código Dart ni `pubspec.yaml` (`assets/rive/` ya está declarado).
- `CatAssetRegistry.hasRiveAsset()` los detectará automáticamente al compilar o ejecutar `flutter run`, activando `CatStateMachine` con Contraste Inverso y manteniendo el fallback SVG únicamente si falta alguno de los `.riv`.
