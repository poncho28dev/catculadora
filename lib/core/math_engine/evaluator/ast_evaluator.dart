import 'dart:math' as math;

import 'package:decimal/decimal.dart';

import '../models/angle_unit.dart';
import '../models/math_error.dart';
import '../parser/ast_node.dart';
import '../parser/input_normalizer.dart';

/// Evaluador del AST que combina aritmética exacta [Decimal]/[Rational]
/// con funciones trascendentes controladas y normalización de ángulos notables.
final class AstEvaluator {
  const AstEvaluator();

  static const int _divisionScale = 15;
  static const int _maxFactorial = 170;
  static const int _maxExactIntPower = 1000;
  static const double _maxLog10Magnitude = 308.0;
  static const double _nearZeroEpsilon = 1e-12;

  static final Decimal piDecimal = Decimal.parse('3.141592653589793');
  static final Decimal eDecimal = Decimal.parse('2.718281828459045');
  static final Decimal _hundred = Decimal.fromInt(100);
  static final Decimal _fullCircle = Decimal.fromInt(360);
  static final Decimal _maxMagnitude = Decimal.parse('1e308');

  Decimal evaluate(AstNode node, {required AngleUnit angleUnit}) {
    final result = _eval(node, angleUnit: angleUnit);
    return _normalizeAndCheckBounds(result);
  }

  Decimal _eval(AstNode node, {required AngleUnit angleUnit}) {
    return switch (node) {
      NumberNode(:final value) => _normalizeAndCheckBounds(value),
      ConstantNode(:final name) => _evalConstant(name),
      GroupedNode(:final inner) => _eval(inner, angleUnit: angleUnit),
      UnaryNode(:final operator, :final operand) => _evalUnary(
        operator,
        _eval(operand, angleUnit: angleUnit),
      ),
      PostfixNode(:final operator, :final operand) => _evalPostfix(
        operator,
        _eval(operand, angleUnit: angleUnit),
      ),
      BinaryNode(:final operator, :final left, :final right) => _evalBinary(
        operator,
        left,
        right,
        angleUnit: angleUnit,
      ),
      FunctionNode(:final name, :final argument) => _evalFunction(
        name,
        _eval(argument, angleUnit: angleUnit),
        angleUnit: angleUnit,
      ),
    };
  }

  Decimal _evalConstant(String name) {
    return switch (name) {
      'pi' => piDecimal,
      'e' => eDecimal,
      _ => throw const MathEngineException(
        type: MathErrorType.syntaxError,
        messageKey: 'math.error.unknown_identifier',
      ),
    };
  }

  Decimal _evalUnary(UnaryOperator operator, Decimal value) {
    return switch (operator) {
      UnaryOperator.plus => value,
      UnaryOperator.minus => value == Decimal.zero ? Decimal.zero : -value,
    };
  }

  Decimal _evalPostfix(PostfixOperator operator, Decimal value) {
    return switch (operator) {
      PostfixOperator.percent => _divideExact(value, _hundred),
      PostfixOperator.factorial => _evalFactorial(value),
    };
  }

  Decimal _evalBinary(
    BinaryOperator operator,
    AstNode leftNode,
    AstNode rightNode, {
    required AngleUnit angleUnit,
  }) {
    final left = _eval(leftNode, angleUnit: angleUnit);

    // Porcentaje relativo moderno: `200 + 10% = 220`, `200 - 15% = 170`.
    // Si el porcentaje va entre paréntesis (`200 + (10%)`), es GroupedNode y se evalúa directo.
    if ((operator == BinaryOperator.add ||
            operator == BinaryOperator.subtract) &&
        rightNode is PostfixNode &&
        rightNode.operator == PostfixOperator.percent) {
      final percentValue = _eval(rightNode.operand, angleUnit: angleUnit);
      final delta = _divideExact(left * percentValue, _hundred);
      final combined = operator == BinaryOperator.add
          ? left + delta
          : left - delta;
      return _normalizeAndCheckBounds(combined);
    }

    final right = _eval(rightNode, angleUnit: angleUnit);

    return switch (operator) {
      BinaryOperator.add => _normalizeAndCheckBounds(left + right),
      BinaryOperator.subtract => _normalizeAndCheckBounds(left - right),
      BinaryOperator.multiply => _normalizeAndCheckBounds(left * right),
      BinaryOperator.divide => _divideExact(left, right),
      BinaryOperator.power => _evalPower(left, right),
    };
  }

  Decimal _divideExact(Decimal numerator, Decimal denominator) {
    if (denominator == Decimal.zero) {
      throw const MathEngineException(
        type: MathErrorType.divisionByZero,
        messageKey: 'math.error.division_by_zero',
      );
    }
    final rational = numerator / denominator;
    final result = rational.toDecimal(scaleOnInfinitePrecision: _divisionScale);
    return _normalizeAndCheckBounds(result);
  }

  Decimal _evalFactorial(Decimal value) {
    if (!value.isInteger || value < Decimal.zero) {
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
    return _normalizeAndCheckBounds(Decimal.fromBigInt(acc));
  }

  Decimal _evalPower(Decimal base, Decimal exponent) {
    if (base == Decimal.zero) {
      if (exponent == Decimal.zero) {
        return Decimal.one;
      }
      if (exponent < Decimal.zero) {
        throw const MathEngineException(
          type: MathErrorType.divisionByZero,
          messageKey: 'math.error.division_by_zero',
        );
      }
      return Decimal.zero;
    }

    if (base == Decimal.one || exponent == Decimal.zero) {
      return Decimal.one;
    }

    if (exponent.isInteger &&
        exponent.abs() <= Decimal.fromInt(_maxExactIntPower)) {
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
          return Decimal.zero;
        }
      }

      final rationalPower = base.toRational().pow(expInt);
      final decimalResult = rationalPower.toDecimal(
        scaleOnInfinitePrecision: _divisionScale,
      );
      return _normalizeAndCheckBounds(decimalResult);
    }

    if (base < Decimal.zero && !exponent.isInteger) {
      throw const MathEngineException(
        type: MathErrorType.domainError,
        messageKey: 'math.error.power_domain',
      );
    }

    final resultDouble = math
        .pow(base.toDouble(), exponent.toDouble())
        .toDouble();
    return _fromDouble(resultDouble, snapTinyToZero: false);
  }

  Decimal _evalFunction(
    String name,
    Decimal argument, {
    required AngleUnit angleUnit,
  }) {
    return switch (name) {
      'sin' => _evalSin(argument, angleUnit),
      'cos' => _evalCos(argument, angleUnit),
      'tan' => _evalTan(argument, angleUnit),
      'ln' => _evalLn(argument),
      'log' => _evalLog10(argument),
      'sqrt' => _evalSqrt(argument),
      _ => throw const MathEngineException(
        type: MathErrorType.syntaxError,
        messageKey: 'math.error.unknown_identifier',
      ),
    };
  }

  Decimal _normalizeDegrees(Decimal degrees) {
    var mod = degrees % _fullCircle;
    if (mod < Decimal.zero) {
      mod += _fullCircle;
    }
    return mod;
  }

  Decimal _evalSin(Decimal argument, AngleUnit angleUnit) {
    if (angleUnit == AngleUnit.degrees) {
      final deg = _normalizeDegrees(argument);
      if (deg == Decimal.zero || deg == Decimal.fromInt(180)) {
        return Decimal.zero;
      }
      if (deg == Decimal.fromInt(90)) {
        return Decimal.one;
      }
      if (deg == Decimal.fromInt(270)) {
        return -Decimal.one;
      }
      if (deg == Decimal.fromInt(30) || deg == Decimal.fromInt(150)) {
        return Decimal.parse('0.5');
      }
      if (deg == Decimal.fromInt(210) || deg == Decimal.fromInt(330)) {
        return Decimal.parse('-0.5');
      }
      final radians = deg.toDouble() * math.pi / 180.0;
      return _fromDouble(math.sin(radians), snapTinyToZero: true);
    }

    return _fromDouble(math.sin(argument.toDouble()), snapTinyToZero: true);
  }

  Decimal _evalCos(Decimal argument, AngleUnit angleUnit) {
    if (angleUnit == AngleUnit.degrees) {
      final deg = _normalizeDegrees(argument);
      if (deg == Decimal.fromInt(90) || deg == Decimal.fromInt(270)) {
        return Decimal.zero;
      }
      if (deg == Decimal.zero) {
        return Decimal.one;
      }
      if (deg == Decimal.fromInt(180)) {
        return -Decimal.one;
      }
      if (deg == Decimal.fromInt(60) || deg == Decimal.fromInt(300)) {
        return Decimal.parse('0.5');
      }
      if (deg == Decimal.fromInt(120) || deg == Decimal.fromInt(240)) {
        return Decimal.parse('-0.5');
      }
      final radians = deg.toDouble() * math.pi / 180.0;
      return _fromDouble(math.cos(radians), snapTinyToZero: true);
    }

    return _fromDouble(math.cos(argument.toDouble()), snapTinyToZero: true);
  }

  Decimal _evalTan(Decimal argument, AngleUnit angleUnit) {
    if (angleUnit == AngleUnit.degrees) {
      final deg = _normalizeDegrees(argument);
      if (deg == Decimal.fromInt(90) || deg == Decimal.fromInt(270)) {
        throw const MathEngineException(
          type: MathErrorType.domainError,
          messageKey: 'math.error.tangent_asymptote',
        );
      }
      if (deg == Decimal.zero || deg == Decimal.fromInt(180)) {
        return Decimal.zero;
      }
      if (deg == Decimal.fromInt(45) || deg == Decimal.fromInt(225)) {
        return Decimal.one;
      }
      if (deg == Decimal.fromInt(135) || deg == Decimal.fromInt(315)) {
        return -Decimal.one;
      }
      final radians = deg.toDouble() * math.pi / 180.0;
      return _fromDouble(math.tan(radians), snapTinyToZero: true);
    }

    final rad = argument.toDouble();
    if (math.cos(rad).abs() < _nearZeroEpsilon) {
      throw const MathEngineException(
        type: MathErrorType.domainError,
        messageKey: 'math.error.tangent_asymptote',
      );
    }
    return _fromDouble(math.tan(rad), snapTinyToZero: true);
  }

  Decimal _evalLn(Decimal argument) {
    if (argument <= Decimal.zero) {
      throw const MathEngineException(
        type: MathErrorType.domainError,
        messageKey: 'math.error.log_domain',
      );
    }
    if (argument == Decimal.one) {
      return Decimal.zero;
    }
    return _fromDouble(math.log(argument.toDouble()), snapTinyToZero: true);
  }

  Decimal _evalLog10(Decimal argument) {
    if (argument <= Decimal.zero) {
      throw const MathEngineException(
        type: MathErrorType.domainError,
        messageKey: 'math.error.log_domain',
      );
    }
    if (argument == Decimal.one) {
      return Decimal.zero;
    }
    return _fromDouble(
      math.log(argument.toDouble()) / math.ln10,
      snapTinyToZero: true,
    );
  }

  Decimal _evalSqrt(Decimal argument) {
    if (argument < Decimal.zero) {
      throw const MathEngineException(
        type: MathErrorType.domainError,
        messageKey: 'math.error.sqrt_domain',
      );
    }
    if (argument == Decimal.zero) {
      return Decimal.zero;
    }
    return _fromDouble(math.sqrt(argument.toDouble()), snapTinyToZero: false);
  }

  Decimal _fromDouble(double value, {required bool snapTinyToZero}) {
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
    if (value == 0.0 || (snapTinyToZero && value.abs() < _nearZeroEpsilon)) {
      return Decimal.zero;
    }

    final precisionText = value.toStringAsPrecision(12);
    final parsed = Decimal.tryParse(precisionText);
    if (parsed == null) {
      throw const MathEngineException(
        type: MathErrorType.overflow,
        messageKey: 'math.error.overflow',
      );
    }
    return _normalizeAndCheckBounds(parsed);
  }

  Decimal _normalizeAndCheckBounds(Decimal value) {
    if (value == Decimal.zero) {
      return Decimal.zero;
    }
    if (value.abs() > _maxMagnitude) {
      throw const MathEngineException(
        type: MathErrorType.overflow,
        messageKey: 'math.error.overflow',
      );
    }
    return value;
  }
}
