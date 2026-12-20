import 'dart:math' as math;

import 'package:decimal/decimal.dart';
import 'package:rational/rational.dart';

import '../models/angle_unit.dart';
import '../models/math_error.dart';
import '../parser/ast_node.dart';
import '../parser/input_normalizer.dart';

/// Evaluador del AST que mantiene aritmética racional exacta ([Rational]) en
/// todos los pasos intermedios (evitando pérdidas como `(1 ÷ 3) × 3 != 1`) y
/// combina funciones trascendentes de alta precisión sin redondeo prematuro.
final class AstEvaluator {
  const AstEvaluator();

  static const int _finalDecimalScale = 15;
  static const int _intermediateGuardScale = 30;
  static const int _maxRationalBits = 2000;
  static const int _maxFactorial = 170;
  static const int _maxExactIntPower = 1000;
  static const double _maxLog10Magnitude = 308.0;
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

  /// Evalúa el AST devolviendo el [Rational] exacto (acotado dentro de los
  /// límites del motor) para reutilizarlo en encadenamientos y memoria.
  Rational evaluateRational(
    AstNode node, {
    required AngleUnit angleUnit,
    Map<String, Rational> variables = const <String, Rational>{},
  }) {
    final result = _eval(node, angleUnit: angleUnit, variables: variables);
    return _checkBounds(result);
  }

  /// Convierte un [Rational] exacto a su representación [Decimal] final
  /// (redondeada half-up a la escala de presentación sin ruido residual).
  Decimal toFinalDecimal(Rational value) => _rationalToFinalDecimal(value);

  Rational _eval(
    AstNode node, {
    required AngleUnit angleUnit,
    required Map<String, Rational> variables,
  }) {
    return switch (node) {
      NumberNode(:final value) => _checkBounds(value.toRational()),
      ConstantNode(:final name) => _evalConstant(name, variables: variables),
      GroupedNode(:final inner) => _eval(
        inner,
        angleUnit: angleUnit,
        variables: variables,
      ),
      UnaryNode(:final operator, :final operand) => _evalUnary(
        operator,
        _eval(operand, angleUnit: angleUnit, variables: variables),
      ),
      PostfixNode(:final operator, :final operand) => _evalPostfix(
        operator,
        _eval(operand, angleUnit: angleUnit, variables: variables),
      ),
      BinaryNode(:final operator, :final left, :final right) => _evalBinary(
        operator,
        left,
        right,
        angleUnit: angleUnit,
        variables: variables,
      ),
      FunctionNode(:final name, :final argument) => _evalFunction(
        name,
        _eval(argument, angleUnit: angleUnit, variables: variables),
        angleUnit: angleUnit,
      ),
    };
  }

  Rational _evalConstant(
    String name, {
    required Map<String, Rational> variables,
  }) {
    final variable = variables[name];
    if (variable != null) {
      return _checkBounds(variable);
    }
    return switch (name) {
      'pi' => _piRational,
      'e' => _eRational,
      _ => throw const MathEngineException(
        type: MathErrorType.syntaxError,
        messageKey: 'math.error.unknown_identifier',
      ),
    };
  }

  Rational _evalUnary(UnaryOperator operator, Rational value) {
    return switch (operator) {
      UnaryOperator.plus => value,
      UnaryOperator.minus => value == Rational.zero ? Rational.zero : -value,
    };
  }

  Rational _evalPostfix(PostfixOperator operator, Rational value) {
    return switch (operator) {
      PostfixOperator.percent => _guardAndCheckBounds(value / _hundred),
      PostfixOperator.factorial => _evalFactorial(value),
    };
  }

  Rational _evalBinary(
    BinaryOperator operator,
    AstNode leftNode,
    AstNode rightNode, {
    required AngleUnit angleUnit,
    required Map<String, Rational> variables,
  }) {
    final left = _eval(leftNode, angleUnit: angleUnit, variables: variables);

    // Porcentaje relativo moderno: `200 + 10% = 220`, `200 - 15% = 170`.
    // Si el porcentaje va entre paréntesis (`200 + (10%)`), es GroupedNode y se evalúa directo.
    if ((operator == BinaryOperator.add ||
            operator == BinaryOperator.subtract) &&
        rightNode is PostfixNode &&
        rightNode.operator == PostfixOperator.percent) {
      final percentValue = _eval(
        rightNode.operand,
        angleUnit: angleUnit,
        variables: variables,
      );
      final delta = (left * percentValue) / _hundred;
      final combined = operator == BinaryOperator.add
          ? left + delta
          : left - delta;
      return _guardAndCheckBounds(combined);
    }

    final right = _eval(rightNode, angleUnit: angleUnit, variables: variables);

    return switch (operator) {
      BinaryOperator.add => _guardAndCheckBounds(left + right),
      BinaryOperator.subtract => _guardAndCheckBounds(left - right),
      BinaryOperator.multiply => _guardAndCheckBounds(left * right),
      BinaryOperator.divide => _divideExact(left, right),
      BinaryOperator.power => _evalPower(left, right),
    };
  }

  Rational _divideExact(Rational numerator, Rational denominator) {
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

  Rational _evalPower(Rational base, Rational exponent) {
    if (base == Rational.zero) {
      if (exponent == Rational.zero) {
        return Rational.one;
      }
      if (exponent < Rational.zero) {
        throw const MathEngineException(
          type: MathErrorType.divisionByZero,
          messageKey: 'math.error.division_by_zero',
        );
      }
      return Rational.zero;
    }

    if (base == Rational.one || exponent == Rational.zero) {
      return Rational.one;
    }

    if (exponent.isInteger &&
        exponent.abs() <= Rational.fromInt(_maxExactIntPower)) {
      final expInt = exponent.toBigInt().toInt();
      final absBaseDouble = base.abs().toDouble();
      if (absBaseDouble.isInfinite) {
        throw const MathEngineException(
          type: MathErrorType.overflow,
          messageKey: 'math.error.overflow',
        );
      }
      if (absBaseDouble > 0) {
        final estimatedLog10 = (math.log(absBaseDouble) / math.ln10) * expInt;
        if (estimatedLog10 > _maxLog10Magnitude) {
          throw const MathEngineException(
            type: MathErrorType.overflow,
            messageKey: 'math.error.overflow',
          );
        }
        if (estimatedLog10 < -_maxLog10Magnitude) {
          return Rational.zero;
        }
      }

      return _guardAndCheckBounds(base.pow(expInt));
    }

    if (base < Rational.zero && !exponent.isInteger) {
      throw const MathEngineException(
        type: MathErrorType.domainError,
        messageKey: 'math.error.power_domain',
      );
    }

    final resultDouble = math
        .pow(base.toDouble(), exponent.toDouble())
        .toDouble();
    return _fromDouble(resultDouble);
  }

  Rational _evalFunction(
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

  Rational _evalSin(Rational argument, AngleUnit angleUnit) {
    if (angleUnit == AngleUnit.degrees) {
      final deg = _normalizeDegrees(argument);
      if (deg == Rational.zero || deg == Rational.fromInt(180)) {
        return Rational.zero;
      }
      if (deg == Rational.fromInt(90)) {
        return Rational.one;
      }
      if (deg == Rational.fromInt(270)) {
        return -Rational.one;
      }
      if (deg == Rational.fromInt(30) || deg == Rational.fromInt(150)) {
        return _half;
      }
      if (deg == Rational.fromInt(210) || deg == Rational.fromInt(330)) {
        return _negHalf;
      }
      // En DEG todos los ceros exactos ya fueron resueltos simbólicamente:
      // nunca aplastamos ángulos muy pequeños (ej. sin(1e-11°)) a cero.
      final radians = deg.toDouble() * math.pi / 180.0;
      return _fromDouble(math.sin(radians));
    }

    if (argument == Rational.zero) {
      return Rational.zero;
    }
    final rad = argument.toDouble();
    final sinVal = math.sin(rad);
    // Solo limpia residuo de múltiplos no nulos de π (ej. sin(π)), nunca ángulos diminutos.
    if (rad.abs() >= 1.0 && sinVal.abs() < _radianRootEpsilon) {
      return Rational.zero;
    }
    return _fromDouble(sinVal);
  }

  Rational _evalCos(Rational argument, AngleUnit angleUnit) {
    if (angleUnit == AngleUnit.degrees) {
      final deg = _normalizeDegrees(argument);
      if (deg == Rational.fromInt(90) || deg == Rational.fromInt(270)) {
        return Rational.zero;
      }
      if (deg == Rational.zero) {
        return Rational.one;
      }
      if (deg == Rational.fromInt(180)) {
        return -Rational.one;
      }
      if (deg == Rational.fromInt(60) || deg == Rational.fromInt(300)) {
        return _half;
      }
      if (deg == Rational.fromInt(120) || deg == Rational.fromInt(240)) {
        return _negHalf;
      }
      final radians = deg.toDouble() * math.pi / 180.0;
      return _fromDouble(math.cos(radians));
    }

    if (argument == Rational.zero) {
      return Rational.one;
    }
    final rad = argument.toDouble();
    final cosVal = math.cos(rad);
    if (cosVal.abs() < _radianRootEpsilon) {
      return Rational.zero;
    }
    return _fromDouble(cosVal);
  }

  Rational _evalTan(Rational argument, AngleUnit angleUnit) {
    if (angleUnit == AngleUnit.degrees) {
      final deg = _normalizeDegrees(argument);
      if (deg == Rational.fromInt(90) || deg == Rational.fromInt(270)) {
        throw const MathEngineException(
          type: MathErrorType.domainError,
          messageKey: 'math.error.tangent_asymptote',
        );
      }
      if (deg == Rational.zero || deg == Rational.fromInt(180)) {
        return Rational.zero;
      }
      if (deg == Rational.fromInt(45) || deg == Rational.fromInt(225)) {
        return Rational.one;
      }
      if (deg == Rational.fromInt(135) || deg == Rational.fromInt(315)) {
        return -Rational.one;
      }
      final radians = deg.toDouble() * math.pi / 180.0;
      return _fromDouble(math.tan(radians));
    }

    if (argument == Rational.zero) {
      return Rational.zero;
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
      return Rational.zero;
    }
    return _fromDouble(tanVal);
  }

  Rational _evalAsin(Rational argument, AngleUnit angleUnit) {
    if (argument < -Rational.one || argument > Rational.one) {
      throw const MathEngineException(
        type: MathErrorType.domainError,
        messageKey: 'math.error.inverse_trig_domain',
      );
    }
    if (argument == Rational.zero) {
      return Rational.zero;
    }
    if (angleUnit == AngleUnit.degrees) {
      if (argument == Rational.one) return Rational.fromInt(90);
      if (argument == -Rational.one) return Rational.fromInt(-90);
      if (argument == _half) return Rational.fromInt(30);
      if (argument == _negHalf) return Rational.fromInt(-30);
      return _fromDouble(math.asin(argument.toDouble()) * 180.0 / math.pi);
    }
    return _fromDouble(math.asin(argument.toDouble()));
  }

  Rational _evalAcos(Rational argument, AngleUnit angleUnit) {
    if (argument < -Rational.one || argument > Rational.one) {
      throw const MathEngineException(
        type: MathErrorType.domainError,
        messageKey: 'math.error.inverse_trig_domain',
      );
    }
    if (argument == Rational.one) {
      return Rational.zero;
    }
    if (angleUnit == AngleUnit.degrees) {
      if (argument == Rational.zero) return Rational.fromInt(90);
      if (argument == -Rational.one) return Rational.fromInt(180);
      if (argument == _half) return Rational.fromInt(60);
      if (argument == _negHalf) return Rational.fromInt(120);
      return _fromDouble(math.acos(argument.toDouble()) * 180.0 / math.pi);
    }
    return _fromDouble(math.acos(argument.toDouble()));
  }

  Rational _evalAtan(Rational argument, AngleUnit angleUnit) {
    if (argument == Rational.zero) {
      return Rational.zero;
    }
    if (angleUnit == AngleUnit.degrees) {
      if (argument == Rational.one) return Rational.fromInt(45);
      if (argument == -Rational.one) return Rational.fromInt(-45);
      return _fromDouble(math.atan(argument.toDouble()) * 180.0 / math.pi);
    }
    return _fromDouble(math.atan(argument.toDouble()));
  }

  Rational _evalLn(Rational argument) {
    if (argument <= Rational.zero) {
      throw const MathEngineException(
        type: MathErrorType.domainError,
        messageKey: 'math.error.log_domain',
      );
    }
    if (argument == Rational.one) {
      return Rational.zero;
    }
    if (argument == _eRational) {
      return Rational.one;
    }
    return _fromDouble(math.log(argument.toDouble()));
  }

  Rational _evalLog10(Rational argument) {
    if (argument <= Rational.zero) {
      throw const MathEngineException(
        type: MathErrorType.domainError,
        messageKey: 'math.error.log_domain',
      );
    }
    if (argument == Rational.one) {
      return Rational.zero;
    }
    return _fromDouble(math.log(argument.toDouble()) / math.ln10);
  }

  Rational _evalSqrt(Rational argument) {
    if (argument < Rational.zero) {
      throw const MathEngineException(
        type: MathErrorType.domainError,
        messageKey: 'math.error.sqrt_domain',
      );
    }
    if (argument == Rational.zero) {
      return Rational.zero;
    }
    if (argument == Rational.one) {
      return Rational.one;
    }

    // Caso exacto para cuadrados perfectos (ej. √144, √(9/4), √0.25).
    final numRoot = _integerSqrt(argument.numerator);
    final denRoot = _integerSqrt(argument.denominator);
    if (numRoot * numRoot == argument.numerator &&
        denRoot * denRoot == argument.denominator) {
      return Rational(numRoot, denRoot);
    }

    // Raíz de alta precisión (32 cifras significativas) con BigInt para que
    // identidades como `√(2)²` o `√(2) =` -> `x² =` resulten en 2 exacto.
    final approx = argument.toDouble();
    if (approx <= 0.0 || !approx.isFinite) {
      return _fromDouble(math.sqrt(approx));
    }
    final approxExp = (math.log(approx) / math.ln10).floor();
    final decimalPlaces = math.max(32, 32 - (approxExp ~/ 2));
    final scaleFactor = BigInt.from(10).pow(decimalPlaces);
    final scaledTarget =
        (argument.numerator * scaleFactor * scaleFactor) ~/
        argument.denominator;
    final scaledRoot = _integerSqrt(scaledTarget);
    return _guardAndCheckBounds(Rational(scaledRoot, scaleFactor));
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

  Rational _fromDouble(double value) {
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
      return Rational.zero;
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
    return _checkBounds(parsed.toRational());
  }

  Rational _guardAndCheckBounds(Rational value) {
    final checked = _checkBounds(value);
    if (checked.numerator.bitLength <= _maxRationalBits &&
        checked.denominator.bitLength <= _maxRationalBits) {
      return checked;
    }
    // Evita crecimiento desmedido de BigInt en cadenas largas manteniendo 30 dígitos.
    return _roundRationalToDecimal(
      checked,
      scale: _intermediateGuardScale,
    ).toRational();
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
    final absDouble = value.abs().toDouble();
    var targetScale = _finalDecimalScale;
    if (absDouble > 0 && absDouble < 1e-6) {
      final approxExp = (math.log(absDouble) / math.ln10).floor();
      targetScale = math.max(_finalDecimalScale, -approxExp + 12);
    }
    return _roundRationalToDecimal(value, scale: targetScale);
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
