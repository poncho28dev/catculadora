# MATH_ENGINE_SPEC.md — Especificación del Motor Matemático

## 1. Objetivos y Alcance

El módulo `lib/core/math_engine/` es un paquete **Dart puro** (cero imports de `flutter`), determinista, inmutable y completamente cubierto por pruebas unitarias. Garantiza:
1. **Aritmética decimal exacta** para operaciones básicas (`0.1 + 0.2 == 0.3`, `1.15 * 100 == 115`, `0.3 - 0.1 == 0.2`).
2. **Evaluación PEMDAS estricta** con soporte para funciones científicas, constantes, paréntesis anidados, operadores unarios y multiplicación implícita.
3. **Cero excepciones no controladas:** toda entrada retorna un `MathResult` sellado (`MathSuccess` o `MathError`).

---

## 2. Arquitectura Interna del Motor

```mermaid
flowchart LR
    Input["String expresión + AngleUnit"] --> Normalizer["InputNormalizer (símbolos Unicode -> internos)"]
    Normalizer --> Lexer["Lexer / Tokenizer"]
    Lexer --> ImplicitMul["ImplicitMultiplicationPass (2π -> 2*π)"]
    ImplicitMul --> Parser["Recursive Descent Parser (PEMDAS -> AST)"]
    Parser --> Evaluator["AstEvaluator (Decimal + Trascendentes controladas)"]
    Evaluator --> Formatter["NumberFormatter (limpieza ceros, notación científica)"]
    Formatter --> Output["MathResult (MathSuccess | MathError)"]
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
                | CONSTANT                            (* π, e *)
                | FUNCTION '(' expression ')'         (* sin, cos, tan, ln, log, √ *)
                | '√' unary                           (* permite √9 además de √(9) *)
                | '(' expression ')' ;
```

### Reglas Especiales de Sintaxis
1. **Normalización de símbolos de entrada:**
   - `×`, `·` → `*`
   - `÷` → `/`
   - `−` (minus sign U+2212) → `-`
   - `pi`, `PI`, `π` → constante `π`
   - `,` → si el usuario pega números, se rechaza o se trata consistentemente según configuración (en el motor base el separador decimal canónico es `.`).
2. **Multiplicación implícita soportada:**
   - Número seguido de constante, función o `(`: `2π`, `3sin(30)`, `2(3+4)` → `2 * π`, `3 * sin(30)`, `2 * (3+4)`.
   - `)` seguido de número, constante, función o `(`: `(2+3)(4+5)`, `(2)3`, `(2)π`.
   - Constante seguida de constante, función o `(`: `πe`, `2π(3)`.
   - Postfijo (`!`, `%`) seguido de número, constante, función o `(`: `3!2` → `3! * 2`.
3. **Semántica del operador `%` (Porcentaje):**
   - **Porcentaje directo / postfijo:** `50%` = `0.5`, `200 * 15%` = `30`, `200 / 50%` = `400`.
   - **Porcentaje relativo en suma/resta (comportamiento esperado en calculadoras modernas):**
     - `A + B%` se evalúa como `A + (A * B / 100)` (ej.: `200 + 10% = 220`).
     - `A - B%` se evalúa como `A - (A * B / 100)` (ej.: `200 - 15% = 170`).
     - Si `B%` está entre paréntesis explícitos (`200 + (10%)`), se evalúa como porcentaje directo (`200.1`).
     - Esta regla debe documentarse claramente y cubrirse con tests específicos.
4. **Auto-cierre de paréntesis en vista previa (opcional y explícito):**
   - En modo *live preview* (`autoCloseParentheses: true`), los paréntesis abiertos sin cerrar al final (ej. `sin(30`) pueden cerrarse implícitamente para ofrecer una vista previa útil; en evaluación estricta o con paréntesis sobrantes (`2+3)`) se devuelve `MathErrorType.unbalancedParentheses`.

---

## 4. Estrategia de Precisión (Decimal Exacto + Funciones Científicas)

### 4.1 Operaciones Exactas con `package:decimal`
- **Suma (`+`), Resta (`-`), Multiplicación (`*`):** 100 % exactas usando `Decimal`.
- **División (`/`):** Usa `Rational` (`a / b`) y convierte a `Decimal` con precisión máxima de **16 dígitos significativos / hasta 15 decimales** (`scaleOnInfinitePrecision: 15`), eliminando ceros finales innecesarios (`1 / 4 = 0.25`, `1 / 3 = 0.333333333333333`).
- **Potencia entera (`a ^ n` donde `n` es entero en `[-1000, 1000]`):** Se calcula con `Decimal.pow(n)` / `Rational.pow(n)` para preservar exactitud decimal (ej. `0.1 ^ 2 == 0.01`, `10 ^ -2 == 0.01`), controlando previamente el tamaño estimado de dígitos para prevenir desbordamientos de memoria.
- **Factorial (`n!`):**
  - Solo válido para enteros no negativos (`n >= 0` y `n == n.truncate()`).
  - Límite superior: `n <= 170` (por encima supera rango seguro y retorna `MathErrorType.overflow`).
  - Se calcula exactamente con `BigInt` → `Decimal.fromBigInt(...)` (ej. `20! = 2432902008176640000` exacto sin pérdida de precisión).

### 4.2 Funciones Trascendentes y Raíces (`sin`, `cos`, `tan`, `ln`, `log`, `√`, `x^y` fraccionario)
- **Conversión angular (`DEG` vs `RAD`):**
  - En modo `DEG`, normalizar el ángulo módulo `360°` antes de convertir a radianes.
  - **Valores exactos en ángulos notables (en `DEG`):**
    - `sin(0°)`, `sin(180°)` → `0` exacto.
    - `sin(90°)` → `1`, `sin(270°)` → `-1`.
    - `sin(30°)`, `sin(150°)` → `0.5`; `sin(210°)`, `sin(330°)` → `-0.5`.
    - `cos(90°)`, `cos(270°)` → `0` exacto.
    - `cos(0°)` → `1`, `cos(180°)` → `-1`.
    - `cos(60°)`, `cos(300°)` → `0.5`; `cos(120°)`, `cos(240°)` → `-0.5`.
    - `tan(0°)`, `tan(180°)` → `0`; `tan(45°)`, `tan(225°)` → `1`; `tan(135°)`, `tan(315°)` → `-1`.
    - `tan(90°)`, `tan(270°)` → `MathErrorType.domainError` (asíntota).
- **Constantes:**
  - `π`: `Decimal.parse('3.141592653589793')`
  - `e`: `Decimal.parse('2.718281828459045')`
- **Redondeo de retorno desde `double`:**
  - Los resultados de `dart:math` (`sin`, `cos`, `tan`, `ln`, `log`, `sqrt`, `pow`) se verifican contra `isNaN` e `isInfinite`, se normalizan a **12 dígitos significativos** (eliminando artefactos tipo `0.9999999999999999` o `1.2246e-16` cuando `|x| < 1e-12` cerca de cero) y se convierten a `Decimal` limpio.

---

## 5. Modelo de Resultados y Errores (`MathResult`)

```dart
sealed class MathResult {
  const MathResult();
}

final class MathSuccess extends MathResult {
  const MathSuccess({
    required this.value,
    required this.formatted,
    required this.isLargeMagnitude,
  });

  final Decimal value;
  final String formatted;
  final bool isLargeMagnitude; // true si |value| >= 1e6 o notación científica -> gato sorprendido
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
  domainError,       // sqrt(-1), ln(0), log(-5), tan(90°), (-2)!, 2.5!, 0^0 opcional / 0^-1
  overflow,          // > 1e100, factorial > 170, potencia desbordada
}
```

### Política para Casos Límite Conocidos
- `x / 0` → `MathErrorType.divisionByZero`.
- `0 ^ (-n)` → `MathErrorType.divisionByZero`.
- `0 ^ 0` → `1` (convención estándar en calculadoras científicas y combinatoria) o documentado explícitamente: **adoptamos `0^0 = 1`** y lo validamos con test.
- `√(x)` con `x < 0` → `MathErrorType.domainError`.
- `ln(x)` o `log(x)` con `x <= 0` → `MathErrorType.domainError`.
- `(-2) ^ 0.5` → `MathErrorType.domainError`.
- `(-3)!` o `2.5!` → `MathErrorType.domainError`.
- `171!` o `10^500` → `MathErrorType.overflow` (umbral máximo de magnitud de resultado: `1e308`, permitiendo hasta `170! ≈ 7.257E306` exacto con `BigInt`).

---

## 6. Formateo de Salida (`NumberFormatter`)

- Elimina ceros decimales a la derecha (`3.500` → `3.5`, `4.0` → `4`).
- Evita `-0` (si `value == Decimal.zero`, siempre se formatea como `0`).
- **Notación estándar** para `0.0001 <= |value| < 1e12` (con separador de miles opcional en capa de presentación para lectura rápida sin alterar el valor crudo reutilizable).
- **Notación científica limpia** (`1.23456789E15` o `1.23E-8`, usando `E` mayúscula para no colisionar con la constante de Euler `e`) cuando `|value| >= 1e12` o `0 < |value| < 1e-6`.
- Flag `isLargeMagnitude`: se activa cuando `|value| >= 1e6` o se presenta en notación científica positiva, disparando el estado `CatMood.surprised` en la mascota.
