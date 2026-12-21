# MATH_ENGINE_SPEC.md — Especificación del Motor Matemático

## 1. Objetivos y Alcance

El módulo `lib/core/math_engine/` es un paquete **Dart puro** (cero imports de `package:flutter`), determinista, inmutable y cubierto por pruebas unitarias. Garantiza:
1. **Aritmética racional y decimal exacta** en operaciones algebraicas e intermedias (`0.1 + 0.2 == 0.3`, `0.3 - 0.1 == 0.2`, `19.99 * 3 == 59.97`, `(1 ÷ 3) × 3 == 1`).
2. **Evaluación PEMDAS estricta** con funciones científicas, constantes, paréntesis anidados, operadores unarios y multiplicación implícita.
3. **Funciones trascendentes sin redondeo prematuro** (`sin(0.00000000001°) × 10¹³ ≈ 1.74532925199433`).
4. **Cero excepciones no controladas:** toda entrada retorna un `MathResult` sellado (`MathSuccess` o `MathError`).

---

## 2. Arquitectura Interna del Motor

```mermaid
flowchart LR
    Input["String expresión + AngleUnit + variables (Rational)"] --> Normalizer["InputNormalizer (símbolos Unicode e inversas -> internos)"]
    Normalizer --> Lexer["Lexer / Tokenizer"]
    Lexer --> ImplicitMul["ImplicitMultiplicationPass (2π -> 2*π)"]
    ImplicitMul --> Parser["RecursiveDescentParser (PEMDAS -> AST)"]
    Parser --> Evaluator["AstEvaluator (Rational exacto + Trascendentes -> Decimal)"]
    Evaluator --> Formatter["NumberFormatter (limpieza ceros, notación científica half-up)"]
    Formatter --> Output["MathResult (MathSuccess con exactValue | MathError)"]
```

---

## 3. Gramática Formal y Precedencia (PEMDAS)

De menor a mayor precedencia:

```ebnf
expression     := additive ;
additive       := multiplicative ( ('+' | '-') multiplicative )* ;
multiplicative := unary ( ('*' | '/') unary )* ;
unary          := ('+' | '-') unary | power ;
power          := postfix ( '^' unary )? ;            (* Asociativa a la derecha: 2^3^2 = 2^(3^2) = 512 *)
postfix        := primary ( '!' | '%' )* ;
primary        := NUMBER
                | VARIABLE                            (* anclas racionales exactas inyectadas vía variables *)
                | CONSTANT                            (* π, e *)
                | FUNCTION '(' expression ')'         (* sin, cos, tan, asin, acos, atan, ln, log, √ *)
                | '√' unary                           (* permite √9 además de √(9) *)
                | '(' expression ')' ;
```

### Reglas Especiales de Sintaxis
1. **Normalización de símbolos de entrada (`InputNormalizer`):**
   - `sin⁻¹` → `asin`, `cos⁻¹` → `acos`, `tan⁻¹` → `atan`
   - `×`, `·`, `✕` → `*`
   - `÷` → `/`
   - `−`, `–`, `—` → `-`
   - `pi`, `PI`, `π` → constante `π`
   - Separador decimal canónico del motor: `.` (el formato regional con comas/espacios se aplica únicamente en la capa de presentación mediante `FormatDisplayNumberUseCase`).
2. **Multiplicación implícita (`ImplicitMultiplicationPass`):**
   - Número seguido de constante, función o `(`: `2π`, `3sin(30)`, `2(3+4)` → `2 * π`, `3 * sin(30)`, `2 * (3+4)`.
   - `)` seguido de número, constante, función o `(`: `(2+3)(4+5)`, `(2)3`, `(2)π`.
   - Constante seguida de constante, función o `(`: `πe`, `2π(3)`.
   - Postfijo (`!`, `%`) seguido de número, constante, función o `(`: `3!2` → `3! * 2`.
3. **Semántica del operador `%` (Porcentaje):**
   - **Porcentaje directo / postfijo:** `50% = 0.5`, `200 * 15% = 30`, `200 / 50% = 400`.
   - **Porcentaje relativo en suma/resta:**
     - `A + B%` se evalúa como `A + (A * B / 100)` (ej.: `200 + 10% = 220`).
     - `A - B%` se evalúa como `A - (A * B / 100)` (ej.: `200 - 15% = 170`).
     - Si `B%` está entre paréntesis explícitos (`200 + (10%)`), el parser lo envuelve en `GroupedNode` y se evalúa como porcentaje directo (`200.1`).
4. **Auto-cierre de paréntesis en vista previa:**
   - Con `autoCloseParentheses: true` (usado en vista previa en vivo), los paréntesis abiertos sin cerrar al final (ej. `sin(30`) se cierran implícitamente para ofrecer vista previa inmediata; con `autoCloseParentheses: false` o paréntesis de cierre sobrantes (`2+3)`), retorna `MathErrorType.unbalancedParentheses`.

---

## 4. Estrategia de Precisión (`Rational` Exacto + `Decimal`)

### 4.1 Evaluación Interna en `Rational` (`package:rational` + `package:decimal`)
- **Suma (`+`), Resta (`-`), Multiplicación (`*`) y División (`/`):** se evalúan internamente como fracciones racionales exactas (`Rational`), evitando truncamientos intermedios (por ejemplo, `(1 ÷ 3) × 3 == 1` exacto).
- **Límites numéricos**. Al superar 2000 bits en el numerador o denominador, la guarda redondea a 30 decimales más el desplazamiento necesario para valores pequeños. El resultado se marca como aproximado. La escala se calcula con enteros. El desplazamiento máximo es 1000 posiciones y el máximo absoluto es `1E308`. Fuera de rango se devuelve `MathErrorType.overflow`.
- **Presentación**. La conversión final usa redondeo a 15 decimales con empates alejados de cero. Para magnitudes menores que `1E-6` se usan 12 decimales más el desplazamiento calculado a partir de la fracción.
- **Potencias**. Se comprueba la paridad del exponente entero con `BigInt`, incluso por encima de 53 bits. Para `|n| <= 1000` se usa `Rational.pow(n)` con límites de tamaño. Para exponentes mayores la magnitud puede ser aproximada. Si esta aproximación de una potencia no nula se reduce a cero, se indica un error de rango.
- **Factorial (`n!`):**
  - Solo válido para enteros no negativos (`n >= 0` y `n.isInteger`).
  - Límite superior: `n <= 170` (`171!` retorna `MathErrorType.overflow`).
  - Calculado con `BigInt` exacto → `Rational(acc)` (`20! = 2432902008176640000`, `170! ≈ 7.257415615E306`).

### 4.2 Funciones Trascendentes, Inversas y Raíces (`sin`, `cos`, `tan`, `asin`, `acos`, `atan`, `ln`, `log`, `√`, `x^y` fraccionario)
- **Ángulos en `DEG`:**
  - Para la tangente se calcula la distancia con signo al múltiplo de 90° más cercano en aritmética racional. Cerca de una asíntota se usa la identidad `tan(90° + d) = -1/tan(d)`.
  - El ángulo se normaliza exactamente módulo `360°` en `Rational`.
  - **Valores exactos simbólicos en ángulos notables:**
    - `sin(0°)`, `sin(180°)` → `0`; `sin(90°)` → `1`; `sin(270°)` → `-1`; `sin(30°)`, `sin(150°)` → `0.5`; `sin(210°)`, `sin(330°)` → `-0.5`.
    - `cos(90°)`, `cos(270°)` → `0`; `cos(0°)` → `1`; `cos(180°)` → `-1`; `cos(60°)`, `cos(300°)` → `0.5`; `cos(120°)`, `cos(240°)` → `-0.5`.
    - `tan(0°)`, `tan(180°)` → `0`; `tan(45°)`, `tan(225°)` → `1`; `tan(135°)`, `tan(315°)` → `-1`; `tan(90°)`, `tan(270°)` → `MathErrorType.domainError` (asíntota).
  - **Sin aplastamiento prematuro a cero:** dado que todos los ceros exactos en grados se resuelven simbólicamente, ángulos diminutos (ej. `sin(0.00000000001°)`) nunca se redondean a `0`.
- **Trigonométricas inversas (`asin`, `acos`, `atan`):**
  - `asin(x)` y `acos(x)` validan `|x| <= 1` (fuera de rango devuelven `MathErrorType.domainError`) y resuelven simbólicamente valores notables en `DEG` (`0`, `±0.5`, `±1`); `atan(x)` devuelve valores exactos en `0` y `±1` (`0°`, `±45°`). En `RAD` devuelven radianes.
- **Precisión y encadenamiento**
  - `MathSuccess.precision` distingue valores racionales exactos, raíces simbólicas y aproximaciones. El campo histórico `exactValue` contiene la fracción de trabajo incluso cuando representa una aproximación.
  - Cerca de uno, `ln` y `log` calculan la diferencia con uno en aritmética racional y aproximan el logaritmo mediante la serie de la tangente hiperbólica inversa.
  - `log(10^n)` reconoce potencias enteras positivas y negativas de diez en la fracción reducida y devuelve el exponente exacto dentro del rango admitido.
  - Para una raíz de un racional exacto se comprueba si el numerador y el denominador son cuadrados perfectos. En los demás casos reales se conserva el radicando junto con una aproximación calculada con enteros escalados. Elevar la raíz al cuadrado o multiplicar dos raíces del mismo radicando recupera el valor exacto con el signo correspondiente. Las operaciones sin simplificación implementada pueden devolver aproximaciones.
  - Al reutilizar un resultado con `=`, memoria o historial, el controlador pasa a `evaluate` las fracciones en `variables` y su procedencia en `origins`. SQLite v5 conserva estos datos. Los registros antiguos conservan los valores disponibles y se consideran aproximados porque se desconoce su procedencia.
- **Ángulos en `RAD`:**
  - `sin(0) = 0`, `cos(0) = 1`, `tan(0) = 0` exactos.
  - La limpieza de residuo flotante (`_radianRootEpsilon = 1e-14`) se aplica en `sin`/`tan` únicamente cuando `|rad| >= 1.0` (para limpiar múltiplos de `π` como `sin(π) ≈ 0` sin destruir ángulos diminutos cercanos a `0`). En `cos`, limpia residuos `< 1e-14` y en `tan` lanza `domainError` si `|cos(rad)| < 1e-14`.
- **Constantes:**
  - `π`: `Decimal.parse('3.141592653589793')`
  - `e`: `Decimal.parse('2.718281828459045')`
- **Retorno desde `double` (`_fromDouble`):**
  - Valida `isNaN` (`domainError`) e `isInfinite` (`overflow`), conserva la precisión completa del `double` IEEE-754 (hasta 17 dígitos) al convertir a `Decimal` → `Rational` y marca el resultado como `MathPrecision.approximate`.

---

## 5. Modelo de Resultados y Errores (`MathResult`)

```dart
sealed class MathResult {
  const MathResult();
}

final class MathSuccess extends MathResult {
  MathSuccess({
    required this.value,
    required this.formatted,
    required this.isLargeMagnitude,
    this.origin = exactOrigin,
    Rational? exactValue,
  }) : exactValue = exactValue ?? value.toRational();

  final Decimal value;
  final ValueOrigin origin;
  MathPrecision get precision => origin.precision;
  final Rational exactValue;
  final String formatted;
  final bool isLargeMagnitude; // true si |value| >= 1,000,000 -> gato sorprendido
}

final class MathError extends MathResult {
  const MathError({
    required this.type,
    required this.messageKey,
    this.position,
  });

  final MathErrorType type;
  final String messageKey;
  final int? position;
}

enum MathErrorType {
  emptyExpression,
  syntaxError,
  unbalancedParentheses,
  divisionByZero,
  domainError,
  overflow,
}
```

### Política para Casos Límite
- `x / 0` y `0 ^ (-n)` → `MathErrorType.divisionByZero`.
- `0 ^ 0` → `1` (convención estándar validada con pruebas).
- `√(x)` con `x < 0` → `MathErrorType.domainError`.
- `asin(x)` o `acos(x)` con `|x| > 1` → `MathErrorType.domainError`.
- `ln(x)` o `log(x)` con `x <= 0` → `MathErrorType.domainError`.
- `(-2) ^ 0.5` → `MathErrorType.domainError`.
- `(-3)!` o `2.5!` → `MathErrorType.domainError`.
- `171!` o `10^500` → `MathErrorType.overflow` (umbral máximo: `1e308`).

---

## 6. Formateo de Salida (`NumberFormatter`)

- Elimina ceros decimales a la derecha (`3.500` → `3.5`, `4.0` → `4`).
- Evita `-0` (`Decimal.zero` siempre se formatea como `0`).
- **Notación estándar** para `1e-6 <= |value| < 1e12` (el agrupamiento de miles y el separador decimal preferido se aplican en UI vía `FormatDisplayNumberUseCase` sin alterar el valor crudo reutilizable).
- **Notación científica limpia** (`1.23456789E15`, `2.5E-8`, hasta `10` cifras significativas con redondeo *half-up* y `E` mayúscula para no colisionar con la constante `e`) cuando `|value| >= 1e12` o `0 < |value| < 1e-6`.
- Bandera `isLargeMagnitude`: `true` cuando `|value| >= 1,000,000`, disparando `CatMood.surprised`.
