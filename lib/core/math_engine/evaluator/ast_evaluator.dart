import 'dart:math' as math;

import 'package:decimal/decimal.dart';
import 'package:rational/rational.dart';

import '../models/angle_unit.dart';
import '../models/math_error.dart';
import '../models/math_precision.dart';
import '../parser/ast_node.dart';
import '../parser/input_normalizer.dart';

/// Conserva las fracciones exactas y distingue raíces simbólicas y aproximaciones.
final class AstEvaluator {
  const AstEvaluator();

  static const int _finalDecimalScale = 15;
  static const int _intermediateGuardScale = 30;
  static const int _maxRationalBits = 2000;
  static const int _maxFactorial = 170;
  static const int _maxExactIntPower = 1000;
  static const int _maxDecimalShift = 1000;
  static const double _radianRootEpsilon = 1e-14;

  static final Decimal piDecimal = Decimal.parse('3.141592653589793');
  static final Decimal eDecimal = Decimal.parse('2.718281828459045');
  static final Rational _piRational = piDecimal.toRational();
  static final Rational _eRational = eDecimal.toRational();
  static final Rational _hundred = Rational.fromInt(100);
  static final Rational _fullCircle = Rational.fromInt(360);
  static final Rational _half = Rational.fromInt(1, 2);
  static final Rational _negHalf = Rational.fromInt(-1, 2);
  static final Rational _maxMagnitude = Decimal.parse('1e308').toRational();

  Decimal evaluate(
    AstNode node, {
    required AngleUnit angleUnit,
    Map<String, Rational> variables = const <String, Rational>{},
  }) {
    final exact = evaluateRational(
      node,
      angleUnit: angleUnit,
      variables: variables,
    );
    return toFinalDecimal(exact);
  }

  /// Compatibilidad con consumidores que solo solicitan el valor numérico.
  Rational evaluateRational(
    AstNode node, {
    required AngleUnit angleUnit,
    Map<String, Rational> variables = const {},
  }) => evaluateValue(node, angleUnit: angleUnit, variables: variables).value;

  EvaluatedValue evaluateValue(
    AstNode node, {
    required AngleUnit angleUnit,
    Map<String, Rational> variables = const {},
    Map<String, ValueOrigin> origins = const {},
  }) {
    final bindings = <String, EvaluatedValue>{
      for (final e in variables.entries)
        e.key: (
          value: _checkBounds(e.value),
          origin: origins[e.key] ?? exactOrigin,
        ),
    };
    return _eval(node, angleUnit, bindings);
  }

  Decimal toFinalDecimal(Rational value) => _rationalToFinalDecimal(value);

  EvaluatedValue _eval(
    AstNode node,
    AngleUnit unit,
    Map<String, EvaluatedValue> bindings,
  ) {
    EvaluatedValue visit(AstNode child) => _eval(child, unit, bindings);
    switch (node) {
      case NumberNode(:final value):
        return exactNumber(_checkBounds(value.toRational()));
      case ConstantNode(:final name):
        return bindings[name] ??
            switch (name) {
              'pi' => approximation(_piRational),
              'e' => approximation(_eRational),
              _ => throw const MathEngineException(
                type: MathErrorType.syntaxError,
                messageKey: 'math.error.unknown_identifier',
              ),
            };
      case GroupedNode(:final inner):
        return visit(inner);
      case UnaryNode(:final operator, :final operand):
        final x = visit(operand);
        return operator == UnaryOperator.minus
            ? (value: -x.value, origin: x.origin)
            : x;
      case PostfixNode(:final operator, :final operand):
        final x = visit(operand);
        final result = operator == PostfixOperator.percent
            ? _guardAndCheckBounds(x.value / _hundred)
            : exactNumber(_evalFactorial(x.value));
        return _propagate(result, x);
      case FunctionNode(:final name, :final argument):
        final x = visit(argument);
        return _propagate(_evalFunction(name, x.value, angleUnit: unit), x);
      case BinaryNode(:final operator, :final left, :final right):
        final a = visit(left);
        if ((operator == BinaryOperator.add ||
                operator == BinaryOperator.subtract) &&
            right is PostfixNode &&
            right.operator == PostfixOperator.percent) {
          final percent = visit(right.operand);
          final delta = a.value * percent.value / _hundred;
          return _propagate(
            _guardAndCheckBounds(
              operator == BinaryOperator.add
                  ? a.value + delta
                  : a.value - delta,
            ),
            a,
            percent,
          );
        }
        return _binary(operator, a, visit(right));
    }
  }

  // Ningún paso aproximado recupera exactitud solo por parecer un entero.
  EvaluatedValue _propagate(
    EvaluatedValue result,
    EvaluatedValue a, [
    EvaluatedValue? b,
  ]) {
    if (a.origin != exactOrigin || (b != null && b.origin != exactOrigin)) {
      return approximation(result.value);
    }
    return result;
  }

  EvaluatedValue _binary(
    BinaryOperator op,
    EvaluatedValue a,
    EvaluatedValue b,
  ) {
    final left = a.value;
    final right = b.value;
    final q = a.origin.radicand;
    // Las dos ramas ya fueron evaluadas y validadas, incluido el dominio de √.
    if (q != null) {
      if (op == BinaryOperator.power &&
          b.origin == exactOrigin &&
          right == Rational.fromInt(2)) {
        return exactNumber(_checkBounds(q));
      }
      if (op == BinaryOperator.multiply && b.origin.radicand == q) {
        final opposite = (left < Rational.zero) != (right < Rational.zero);
        return exactNumber(_checkBounds(opposite ? -q : q));
      }
    }
    if (op == BinaryOperator.add || op == BinaryOperator.subtract) {
      if (b.origin == exactOrigin && right == Rational.zero) return a;
      if (a.origin == exactOrigin && left == Rational.zero) {
        return (
          value: op == BinaryOperator.add ? right : -right,
          origin: b.origin,
        );
      }
    }
    final result = switch (op) {
      BinaryOperator.add => _guardAndCheckBounds(left + right),
      BinaryOperator.subtract => _guardAndCheckBounds(left - right),
      BinaryOperator.multiply => _guardAndCheckBounds(left * right),
      BinaryOperator.divide => _divideExact(left, right),
      BinaryOperator.power => _evalPower(left, right),
    };
    return _propagate(result, a, b);
  }

  EvaluatedValue _divideExact(Rational numerator, Rational denominator) {
    if (denominator == Rational.zero) {
      throw const MathEngineException(
        type: MathErrorType.divisionByZero,
        messageKey: 'math.error.division_by_zero',
      );
    }
    return _guardAndCheckBounds(numerator / denominator);
  }

  Rational _evalFactorial(Rational value) {
    if (!value.isInteger || value < Rational.zero) {
      throw const MathEngineException(
        type: MathErrorType.domainError,
        messageKey: 'math.error.factorial_domain',
      );
    }

    final bigN = value.toBigInt();
    if (bigN > BigInt.from(_maxFactorial)) {
      throw const MathEngineException(
        type: MathErrorType.overflow,
        messageKey: 'math.error.overflow',
      );
    }

    final n = bigN.toInt();
    var acc = BigInt.one;
    for (var i = 2; i <= n; i++) {
      acc *= BigInt.from(i);
    }
    return _checkBounds(Rational(acc));
  }

  EvaluatedValue _evalPower(Rational base, Rational exponent) {
    if (base == Rational.zero) {
      if (exponent == Rational.zero) {
        return exactNumber(Rational.one);
      }
      if (exponent < Rational.zero) {
        throw const MathEngineException(
          type: MathErrorType.divisionByZero,
          messageKey: 'math.error.division_by_zero',
        );
      }
      return exactNumber(Rational.zero);
    }

    if (base == Rational.one || exponent == Rational.zero) {
      return exactNumber(Rational.one);
    }

    final negative = base < Rational.zero;
    if (negative && !exponent.isInteger) {
      throw const MathEngineException(
        type: MathErrorType.domainError,
        messageKey: 'math.error.power_domain',
      );
    }
    // La conversión a double pierde la paridad a partir de 2^53.
    final negate = negative && exponent.numerator.isOdd;
    if (base == -Rational.one) {
      return exactNumber(negate ? -Rational.one : Rational.one);
    }
    if (exponent.isInteger &&
        exponent.abs() <= Rational.fromInt(_maxExactIntPower)) {
      final n = exponent.numerator.toInt();
      // Acotar el tamaño antes de elevar, sin descartar subnormales.
      final bits = base.numerator.abs().bitLength - base.denominator.bitLength;
      if (bits * n - n.abs() > 1024 ||
          bits * n + n.abs() < -4 * _maxDecimalShift) {
        _rangeError();
      }
      return _guardAndCheckBounds(base.pow(n));
    }

    final absolute = base.abs();
    final numeric = absolute.toDouble();
    final nearOne = (absolute - Rational.one).abs() < Rational.fromInt(1, 10);
    final magnitude = nearOne || numeric < 1e-300 || !numeric.isFinite
        ? math.exp((_logApproximation(absolute).value * exponent).toDouble())
        : math.pow(numeric, exponent.toDouble()).toDouble();
    if (magnitude == 0) _rangeError();
    return _fromDouble(negate ? -magnitude : magnitude);
  }

  Never _rangeError() => throw const MathEngineException(
    type: MathErrorType.overflow,
    messageKey: 'math.error.overflow',
  );

  EvaluatedValue _evalFunction(
    String name,
    Rational argument, {
    required AngleUnit angleUnit,
  }) {
    return switch (name) {
      'sin' => _evalSin(argument, angleUnit),
      'cos' => _evalCos(argument, angleUnit),
      'tan' => _evalTan(argument, angleUnit),
      'asin' => _evalAsin(argument, angleUnit),
      'acos' => _evalAcos(argument, angleUnit),
      'atan' => _evalAtan(argument, angleUnit),
      'ln' => _evalLn(argument),
      'log' => _evalLog10(argument),
      'sqrt' => _evalSqrt(argument),
      _ => throw const MathEngineException(
        type: MathErrorType.syntaxError,
        messageKey: 'math.error.unknown_identifier',
      ),
    };
  }

  Rational _normalizeDegrees(Rational degrees) {
    var mod = degrees % _fullCircle;
    if (mod < Rational.zero) {
      mod += _fullCircle;
    }
    return mod;
  }

  EvaluatedValue _evalSin(Rational argument, AngleUnit angleUnit) {
    if (angleUnit == AngleUnit.degrees) {
      final deg = _normalizeDegrees(argument);
      if (deg == Rational.zero || deg == Rational.fromInt(180)) {
        return exactNumber(Rational.zero);
      }
      if (deg == Rational.fromInt(90)) {
        return exactNumber(Rational.one);
      }
      if (deg == Rational.fromInt(270)) {
        return exactNumber(-Rational.one);
      }
      if (deg == Rational.fromInt(30) || deg == Rational.fromInt(150)) {
        return exactNumber(_half);
      }
      if (deg == Rational.fromInt(210) || deg == Rational.fromInt(330)) {
        return exactNumber(_negHalf);
      }
      // En DEG todos los ceros exactos ya fueron resueltos simbólicamente:
      // nunca aplastamos ángulos muy pequeños (ej. sin(1e-11°)) a cero.
      final radians = deg.toDouble() * math.pi / 180.0;
      return _fromDouble(math.sin(radians));
    }

    if (argument == Rational.zero) {
      return exactNumber(Rational.zero);
    }
    final rad = argument.toDouble();
    final sinVal = math.sin(rad);
    // Solo limpia residuo de múltiplos no nulos de π (ej. sin(π)), nunca ángulos diminutos.
    if (rad.abs() >= 1.0 && sinVal.abs() < _radianRootEpsilon) {
      return approximation(Rational.zero);
    }
    return _fromDouble(sinVal);
  }

  EvaluatedValue _evalCos(Rational argument, AngleUnit angleUnit) {
    if (angleUnit == AngleUnit.degrees) {
      final deg = _normalizeDegrees(argument);
      if (deg == Rational.fromInt(90) || deg == Rational.fromInt(270)) {
        return exactNumber(Rational.zero);
      }
      if (deg == Rational.zero) {
        return exactNumber(Rational.one);
      }
      if (deg == Rational.fromInt(180)) {
        return exactNumber(-Rational.one);
      }
      if (deg == Rational.fromInt(60) || deg == Rational.fromInt(300)) {
        return exactNumber(_half);
      }
      if (deg == Rational.fromInt(120) || deg == Rational.fromInt(240)) {
        return exactNumber(_negHalf);
      }
      final radians = deg.toDouble() * math.pi / 180.0;
      return _fromDouble(math.cos(radians));
    }

    if (argument == Rational.zero) {
      return exactNumber(Rational.one);
    }
    final rad = argument.toDouble();
    final cosVal = math.cos(rad);
    if (cosVal.abs() < _radianRootEpsilon) {
      return approximation(Rational.zero);
    }
    return _fromDouble(cosVal);
  }

  EvaluatedValue _evalTan(Rational argument, AngleUnit angleUnit) {
    if (angleUnit == AngleUnit.degrees) {
      final deg = _normalizeDegrees(argument);
      if (deg == Rational.fromInt(90) || deg == Rational.fromInt(270)) {
        throw const MathEngineException(
          type: MathErrorType.domainError,
          messageKey: 'math.error.tangent_asymptote',
        );
      }
      if (deg == Rational.zero || deg == Rational.fromInt(180)) {
        return exactNumber(Rational.zero);
      }
      if (deg == Rational.fromInt(45) || deg == Rational.fromInt(225)) {
        return exactNumber(Rational.one);
      }
      if (deg == Rational.fromInt(135) || deg == Rational.fromInt(315)) {
        return exactNumber(-Rational.one);
      }
      // Reducir en racionales antes de convertir para distinguir ambos lados del polo.
      final angle = deg % Rational.fromInt(180);
      final offset = angle - Rational.fromInt(90);
      if (offset.abs() < Rational.fromInt(45)) {
        return _fromDouble(-1.0 / math.tan(offset.toDouble() * math.pi / 180));
      }
      final reduced = angle > Rational.fromInt(90)
          ? angle - Rational.fromInt(180)
          : angle;
      return _fromDouble(math.tan(reduced.toDouble() * math.pi / 180));
    }

    if (argument == Rational.zero) {
      return exactNumber(Rational.zero);
    }
    final rad = argument.toDouble();
    if (math.cos(rad).abs() < _radianRootEpsilon) {
      throw const MathEngineException(
        type: MathErrorType.domainError,
        messageKey: 'math.error.tangent_asymptote',
      );
    }
    final tanVal = math.tan(rad);
    if (rad.abs() >= 1.0 && tanVal.abs() < _radianRootEpsilon) {
      return approximation(Rational.zero);
    }
    return _fromDouble(tanVal);
  }

  EvaluatedValue _evalAsin(Rational argument, AngleUnit angleUnit) {
    if (argument < -Rational.one || argument > Rational.one) {
      throw const MathEngineException(
        type: MathErrorType.domainError,
        messageKey: 'math.error.inverse_trig_domain',
      );
    }
    if (argument == Rational.zero) {
      return exactNumber(Rational.zero);
    }
    if (angleUnit == AngleUnit.degrees) {
      if (argument == Rational.one) return exactNumber(Rational.fromInt(90));
      if (argument == -Rational.one) return exactNumber(Rational.fromInt(-90));
      if (argument == _half) return exactNumber(Rational.fromInt(30));
      if (argument == _negHalf) return exactNumber(Rational.fromInt(-30));
      return _fromDouble(math.asin(argument.toDouble()) * 180.0 / math.pi);
    }
    return _fromDouble(math.asin(argument.toDouble()));
  }

  EvaluatedValue _evalAcos(Rational argument, AngleUnit angleUnit) {
    if (argument < -Rational.one || argument > Rational.one) {
      throw const MathEngineException(
        type: MathErrorType.domainError,
        messageKey: 'math.error.inverse_trig_domain',
      );
    }
    if (argument == Rational.one) {
      return exactNumber(Rational.zero);
    }
    if (angleUnit == AngleUnit.degrees) {
      if (argument == Rational.zero) return exactNumber(Rational.fromInt(90));
      if (argument == -Rational.one) return exactNumber(Rational.fromInt(180));
      if (argument == _half) return exactNumber(Rational.fromInt(60));
      if (argument == _negHalf) return exactNumber(Rational.fromInt(120));
      return _fromDouble(math.acos(argument.toDouble()) * 180.0 / math.pi);
    }
    return _fromDouble(math.acos(argument.toDouble()));
  }

  EvaluatedValue _evalAtan(Rational argument, AngleUnit angleUnit) {
    if (argument == Rational.zero) {
      return exactNumber(Rational.zero);
    }
    if (angleUnit == AngleUnit.degrees) {
      if (argument == Rational.one) return exactNumber(Rational.fromInt(45));
      if (argument == -Rational.one) return exactNumber(Rational.fromInt(-45));
      return _fromDouble(math.atan(argument.toDouble()) * 180.0 / math.pi);
    }
    return _fromDouble(math.atan(argument.toDouble()));
  }

  EvaluatedValue _evalLn(Rational argument) {
    if (argument <= Rational.zero) {
      throw const MathEngineException(
        type: MathErrorType.domainError,
        messageKey: 'math.error.log_domain',
      );
    }
    if (argument == Rational.one) {
      return exactNumber(Rational.zero);
    }
    if (argument == _eRational) {
      return exactNumber(Rational.one);
    }
    return _logApproximation(argument);
  }

  EvaluatedValue _evalLog10(Rational argument) {
    if (argument <= Rational.zero) {
      throw const MathEngineException(
        type: MathErrorType.domainError,
        messageKey: 'math.error.log_domain',
      );
    }
    if (argument == Rational.one) {
      return exactNumber(Rational.zero);
    }
    // Una fracción reducida 10^k solo puede tener un 1 en uno de sus lados.
    if (argument.numerator == BigInt.one ||
        argument.denominator == BigInt.one) {
      final inverse = argument.numerator == BigInt.one;
      final digits = (inverse ? argument.denominator : argument.numerator)
          .toString();
      if (RegExp(r'^10*$').hasMatch(digits)) {
        return exactNumber(
          Rational.fromInt((digits.length - 1) * (inverse ? -1 : 1)),
        );
      }
    }
    return _logApproximation(argument, base10: true);
  }

  EvaluatedValue _logApproximation(Rational x, {bool base10 = false}) {
    final delta = x - Rational.one;
    if (delta.abs() < Rational.fromInt(1, 10)) {
      // ln(1+d) = 2 atanh(d/(2+d)). El primer término conserva incluso
      // diferencias demasiado pequeñas para representarse en double.
      final z = delta / (x + Rational.one);
      final t = z.toDouble();
      var factor = 0.0;
      for (var k = 13; k >= 3; k -= 2) {
        factor = 1.0 / k + t * t * factor;
      }
      final scale = 2 * (1 + t * t * factor) / (base10 ? math.ln10 : 1);
      return approximation(z * Decimal.parse(scale.toString()).toRational());
    }
    final numeric = x.toDouble();
    final ln = numeric.isFinite && numeric >= 1e-300
        ? math.log(numeric)
        : _logInteger(x.numerator) - _logInteger(x.denominator);
    return _fromDouble(base10 ? ln / math.ln10 : ln);
  }

  double _logInteger(BigInt n) {
    final shift = math.max(0, n.bitLength - 53);
    return math.log((n >> shift).toDouble()) + shift * math.ln2;
  }

  EvaluatedValue _evalSqrt(Rational argument) {
    if (argument < Rational.zero) {
      throw const MathEngineException(
        type: MathErrorType.domainError,
        messageKey: 'math.error.sqrt_domain',
      );
    }
    if (argument == Rational.zero) {
      return exactNumber(Rational.zero);
    }
    if (argument == Rational.one) {
      return exactNumber(Rational.one);
    }

    // Caso exacto para cuadrados perfectos (ej. √144, √(9/4), √0.25).
    final numRoot = _integerSqrt(argument.numerator);
    final denRoot = _integerSqrt(argument.denominator);
    if (numRoot * numRoot == argument.numerator &&
        denRoot * denRoot == argument.denominator) {
      return exactNumber(Rational(numRoot, denRoot));
    }

    // Raíz de alta precisión (32 cifras significativas) con BigInt para que
    // identidades como `√(2)²` o `√(2) =` -> `x² =` resulten en 2 exacto.
    final decimalPlaces = 32 + (_decimalShift(argument) + 1) ~/ 2;
    final scaleFactor = BigInt.from(10).pow(decimalPlaces);
    final scaledTarget =
        (argument.numerator * scaleFactor * scaleFactor) ~/
        argument.denominator;
    final scaledRoot = _integerSqrt(scaledTarget);
    return (
      value: _checkBounds(Rational(scaledRoot, scaleFactor)),
      origin: (precision: MathPrecision.symbolic, radicand: argument),
    );
  }

  BigInt _integerSqrt(BigInt n) {
    if (n <= BigInt.zero) {
      return BigInt.zero;
    }
    if (n < BigInt.from(4)) {
      return BigInt.one;
    }
    var x = BigInt.one << ((n.bitLength + 1) >> 1);
    while (true) {
      final y = (x + (n ~/ x)) >> 1;
      if (y >= x) {
        return x;
      }
      x = y;
    }
  }

  EvaluatedValue _fromDouble(double value) {
    if (value.isNaN) {
      throw const MathEngineException(
        type: MathErrorType.domainError,
        messageKey: 'math.error.domain',
      );
    }
    if (value.isInfinite) {
      throw const MathEngineException(
        type: MathErrorType.overflow,
        messageKey: 'math.error.overflow',
      );
    }
    if (value == 0.0) {
      return approximation(Rational.zero);
    }

    // Conserva la precisión completa del double IEEE-754 (hasta 17 dígitos)
    // en pasos intermedios; el redondeo a 15 decimales ocurre solo al presentar.
    final precisionText = value.toString();
    final parsed = Decimal.tryParse(precisionText);
    if (parsed == null) {
      throw const MathEngineException(
        type: MathErrorType.overflow,
        messageKey: 'math.error.overflow',
      );
    }
    return approximation(_checkBounds(parsed.toRational()));
  }

  EvaluatedValue _guardAndCheckBounds(Rational value) {
    final checked = _checkBounds(value);
    if (checked.numerator.bitLength <= _maxRationalBits &&
        checked.denominator.bitLength <= _maxRationalBits) {
      return exactNumber(checked);
    }
    // Evita crecimiento desmedido de BigInt en cadenas largas manteniendo 30 dígitos.
    return approximation(
      _roundRationalToDecimal(
        checked,
        scale: _intermediateGuardScale + _decimalShift(checked),
      ).toRational(),
    );
  }

  Rational _checkBounds(Rational value) {
    if (value == Rational.zero) {
      return Rational.zero;
    }
    if (value.abs() > _maxMagnitude) {
      throw const MathEngineException(
        type: MathErrorType.overflow,
        messageKey: 'math.error.overflow',
      );
    }
    return value;
  }

  Decimal _rationalToFinalDecimal(Rational value) {
    if (value == Rational.zero) {
      return Decimal.zero;
    }
    if (value.isInteger) {
      return Decimal.fromBigInt(value.numerator);
    }

    // Redondea half-up a 15 decimales (o escala dinámica si |valor| < 1e-6)
    // tanto para decimales periódicos como para resultados trascendentes de alta precisión.
    final scale = value.abs() < Rational.fromInt(1, 1000000)
        ? _decimalShift(value) + 12
        : _finalDecimalScale;
    return _roundRationalToDecimal(value, scale: scale);
  }

  // Escala decimal sin convertir el denominador a double.
  int _decimalShift(Rational value) {
    final n = value.numerator.abs();
    final d = value.denominator;
    if (n >= d || n == BigInt.zero) return 0;
    if (d.bitLength - n.bitLength > 4 * _maxDecimalShift) _rangeError();
    var shift = d.toString().length - n.toString().length;
    if (n * BigInt.from(10).pow(shift) < d) shift++;
    if (shift > _maxDecimalShift) _rangeError();
    return shift;
  }

  Decimal _roundRationalToDecimal(Rational value, {required int scale}) {
    final factor = BigInt.from(10).pow(scale);
    final scaled = value * Rational(factor);
    final num = scaled.numerator;
    final den = scaled.denominator;
    final quotient = num ~/ den;
    final remainder = num.remainder(den);

    // Redondeo estándar half-away-from-zero (2 ÷ 3 -> ...667, no ...666).
    final twiceAbsRem = remainder.abs() * BigInt.two;
    final roundedInt = twiceAbsRem >= den
        ? (num.isNegative ? quotient - BigInt.one : quotient + BigInt.one)
        : quotient;

    if (roundedInt == BigInt.zero) {
      return Decimal.zero;
    }
    return Rational(roundedInt, factor).toDecimal();
  }
}
