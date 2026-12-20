import 'package:catculador/core/math_engine/math_engine.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const engine = MathEngineService();

  MathSuccess expectSuccess(
    String expression, {
    AngleUnit angleUnit = AngleUnit.degrees,
    bool autoCloseParentheses = false,
  }) {
    final result = engine.evaluate(
      expression,
      angleUnit: angleUnit,
      autoCloseParentheses: autoCloseParentheses,
    );
    expect(
      result,
      isA<MathSuccess>(),
      reason:
          'Se esperaba MathSuccess para "$expression", '
          'pero se obtuvo $result',
    );
    return result as MathSuccess;
  }

  MathError expectError(
    String expression,
    MathErrorType expectedType, {
    AngleUnit angleUnit = AngleUnit.degrees,
    bool autoCloseParentheses = false,
  }) {
    final result = engine.evaluate(
      expression,
      angleUnit: angleUnit,
      autoCloseParentheses: autoCloseParentheses,
    );
    expect(
      result,
      isA<MathError>(),
      reason:
          'Se esperaba MathError($expectedType) para "$expression", '
          'pero se obtuvo $result',
    );
    final error = result as MathError;
    expect(error.type, expectedType);
    return error;
  }

  group('Aritmética decimal exacta (sin errores IEEE 754)', () {
    test('0.1 + 0.2 == 0.3 exacto', () {
      final result = expectSuccess('0.1 + 0.2');
      expect(result.value, Decimal.parse('0.3'));
      expect(result.formatted, '0.3');
    });

    test('0.3 - 0.1 == 0.2 y 19.99 * 3 == 59.97', () {
      expect(expectSuccess('0.3 - 0.1').formatted, '0.2');
      expect(expectSuccess('19.99 × 3').formatted, '59.97');
      expect(expectSuccess('1 ÷ 8').formatted, '0.125');
      expect(expectSuccess('0.1 ^ 2').formatted, '0.01');
    });

    test('símbolos Unicode de calculadora (×, ÷, −)', () {
      expect(expectSuccess('12 ÷ 4 × 3 − 5').formatted, '4');
    });

    test('evita -0 y recorta ceros decimales innecesarios', () {
      expect(expectSuccess('-0').formatted, '0');
      expect(expectSuccess('0 × -5').formatted, '0');
      expect(expectSuccess('3.500 + 0.500').formatted, '4');
    });

    test(
      'aritmética racional exacta en pasos intermedios ((1 ÷ 3) × 3 == 1)',
      () {
        expect(expectSuccess('(1 ÷ 3) × 3').formatted, '1');
        expect(expectSuccess('(1 ÷ 7) × 7').formatted, '1');
        expect(expectSuccess('(2 ÷ 3) + (1 ÷ 3)').formatted, '1');
        expect(expectSuccess('1 ÷ (1 ÷ 3)').formatted, '3');
        expect(expectSuccess('(1 ÷ 3) ^ 2 × 9').formatted, '1');
        expect(expectSuccess('sin(90 ÷ 3)').formatted, '0.5');
        // Redondeo correcto half-up en decimales periódicos finales
        expect(expectSuccess('2 ÷ 3').formatted, '0.666666666666667');
        // Decimales periódicos muy pequeños no se truncan a 0
        final tinyRepeating = expectSuccess('1 ÷ (3 × 10 ^ 15)');
        expect(
          tinyRepeating.value.toDouble(),
          closeTo(3.3333333333e-16, 1e-24),
        );
      },
    );
  });

  group('Precedencia PEMDAS, asociatividad y operadores unarios', () {
    test('multiplicación y división preceden a suma y resta', () {
      expect(expectSuccess('2 + 3 * 4').formatted, '14');
      expect(expectSuccess('(2 + 3) * 4').formatted, '20');
      expect(expectSuccess('20 - 12 / 3 + 2').formatted, '18');
    });

    test('potenciación es asociativa a la derecha', () {
      expect(expectSuccess('2 ^ 3 ^ 2').formatted, '512');
    });

    test('unario negativo con potencia sigue convención matemática', () {
      expect(expectSuccess('-2 ^ 2').formatted, '-4');
      expect(expectSuccess('(-2) ^ 2').formatted, '4');
      expect(expectSuccess('2 ^ -3').formatted, '0.125');
      expect(expectSuccess('-2 ^ -2').formatted, '-0.25');
      expect(expectSuccess('0 ^ 0').formatted, '1');
    });

    test('múltiples signos unarios consecutivos', () {
      expect(expectSuccess('--5').formatted, '5');
      expect(expectSuccess('5 + -3').formatted, '2');
      expect(expectSuccess('5 - -3').formatted, '8');
    });
  });

  group('Multiplicación implícita', () {
    test('número seguido de paréntesis, constante o función', () {
      expect(expectSuccess('2(3 + 4)').formatted, '14');
      expect(expectSuccess('(2 + 1)(3 + 1)').formatted, '12');
      expect(expectSuccess('(2)3').formatted, '6');
      expect(expectSuccess('2sin(30)').formatted, '1');
      expect(expectSuccess('2√9').formatted, '6');
    });

    test('constantes adyacentes y factorial implícito', () {
      expect(expectSuccess('3!2').formatted, '12');
      final piTimesE = expectSuccess('πe');
      expect(piTimesE.value.toDouble(), closeTo(8.53973422267, 1e-9));
      final twoEPlusOne = expectSuccess('2e + 1');
      expect(twoEPlusOne.value.toDouble(), closeTo(6.4365636569, 1e-9));
    });

    test(
      'dos números separados por espacio siguen siendo error de sintaxis',
      () {
        expectError('2 3', MathErrorType.syntaxError);
      },
    );
  });

  group('Porcentajes (directo y relativo en suma/resta)', () {
    test('porcentaje directo y en multiplicación/división', () {
      expect(expectSuccess('50%').formatted, '0.5');
      expect(expectSuccess('200 * 10%').formatted, '20');
      expect(expectSuccess('200 / 50%').formatted, '400');
    });

    test('porcentaje relativo en suma y resta', () {
      expect(expectSuccess('200 + 10%').formatted, '220');
      expect(expectSuccess('200 - 15%').formatted, '170');
    });

    test(
      'porcentaje entre paréntesis explícitos se evalúa de forma directa',
      () {
        expect(expectSuccess('200 + (10%)').formatted, '200.1');
      },
    );
  });

  group(
    'Funciones científicas (DEG / RAD), raíces, logaritmos y factorial',
    () {
      test('ángulos notables exactos en DEG', () {
        expect(expectSuccess('sin(0)').formatted, '0');
        expect(expectSuccess('sin(30)').formatted, '0.5');
        expect(expectSuccess('sin(90)').formatted, '1');
        expect(expectSuccess('sin(180)').formatted, '0');
        expect(expectSuccess('sin(270)').formatted, '-1');
        expect(expectSuccess('sin(-90)').formatted, '-1');

        expect(expectSuccess('cos(0)').formatted, '1');
        expect(expectSuccess('cos(60)').formatted, '0.5');
        expect(expectSuccess('cos(90)').formatted, '0');
        expect(expectSuccess('cos(180)').formatted, '-1');

        expect(expectSuccess('tan(0)').formatted, '0');
        expect(expectSuccess('tan(45)').formatted, '1');
        expect(expectSuccess('tan(135)').formatted, '-1');
        expect(expectSuccess('tan(180)').formatted, '0');
      });

      test('trigonometría en RAD', () {
        expect(
          expectSuccess('sin(π / 2)', angleUnit: AngleUnit.radians).formatted,
          '1',
        );
        expect(
          expectSuccess('sin(π)', angleUnit: AngleUnit.radians).formatted,
          '0',
        );
        expect(
          expectSuccess('cos(π)', angleUnit: AngleUnit.radians).formatted,
          '-1',
        );
        expect(
          expectSuccess('cos(π / 2)', angleUnit: AngleUnit.radians).formatted,
          '0',
        );
      });

      test('ángulos muy pequeños no sufren redondeo prematuro a cero', () {
        final tinySinDeg = expectSuccess('sin(0.00000000001) × 10 ^ 13');
        expect(tinySinDeg.value.toDouble(), closeTo(1.74532925199433, 1e-10));

        final tinyTanDeg = expectSuccess('tan(0.00000000001) × 10 ^ 13');
        expect(tinyTanDeg.value.toDouble(), closeTo(1.74532925199433, 1e-10));

        final tinySinRad = expectSuccess(
          'sin(0.00000000001) × 10 ^ 13',
          angleUnit: AngleUnit.radians,
        );
        expect(tinySinRad.value.toDouble(), closeTo(100.0, 1e-10));
      });

      test('ln, log base 10 y raíz cuadrada', () {
        expect(expectSuccess('ln(1)').formatted, '0');
        expect(expectSuccess('ln(e)').formatted, '1');
        expect(expectSuccess('log(1)').formatted, '0');
        expect(expectSuccess('log(1000)').formatted, '3');
        expect(expectSuccess('√144').formatted, '12');
        expect(expectSuccess('√(9 + 7)').formatted, '4');
        expect(expectSuccess('sqrt(81)').formatted, '9');
      });

      test('funciones trigonométricas inversas exactas (asin, acos, atan)', () {
        expect(expectSuccess('asin(0)').formatted, '0');
        expect(expectSuccess('asin(0.5)').formatted, '30');
        expect(expectSuccess('sin⁻¹(0.5)').formatted, '30');
        expect(expectSuccess('asin(1)').formatted, '90');
        expect(expectSuccess('asin(-1)').formatted, '-90');
        expect(expectSuccess('acos(1)').formatted, '0');
        expect(expectSuccess('acos(0.5)').formatted, '60');
        expect(expectSuccess('acos(0)').formatted, '90');
        expect(expectSuccess('acos(-1)').formatted, '180');
        expect(expectSuccess('atan(0)').formatted, '0');
        expect(expectSuccess('atan(1)').formatted, '45');
        expect(expectSuccess('atan(-1)').formatted, '-45');
      });

      test('factorial exacto con BigInt hasta 170!', () {
        expect(expectSuccess('0!').formatted, '1');
        expect(expectSuccess('1!').formatted, '1');
        expect(expectSuccess('5!').formatted, '120');
        expect(
          expectSuccess('20!').value,
          Decimal.parse('2432902008176640000'),
        );
        final maxFact = expectSuccess('170!');
        expect(maxFact.isLargeMagnitude, isTrue);
        expect(maxFact.formatted, contains('E306'));
      });
    },
  );

  group('Manejo seguro de errores, límites y vista previa', () {
    test('expresión vacía', () {
      expectError('', MathErrorType.emptyExpression);
      expectError('   ', MathErrorType.emptyExpression);
    });

    test('división por cero', () {
      expectError('1 / 0', MathErrorType.divisionByZero);
      expectError('5 / (2 - 2)', MathErrorType.divisionByZero);
      expectError('0 ^ -1', MathErrorType.divisionByZero);
    });

    test('errores de dominio matemático', () {
      expectError('√(-4)', MathErrorType.domainError);
      expectError('ln(0)', MathErrorType.domainError);
      expectError('ln(-5)', MathErrorType.domainError);
      expectError('log(0)', MathErrorType.domainError);
      expectError('log(-1)', MathErrorType.domainError);
      expectError('tan(90)', MathErrorType.domainError);
      expectError('tan(270)', MathErrorType.domainError);
      expectError(
        'tan(π / 2)',
        MathErrorType.domainError,
        angleUnit: AngleUnit.radians,
      );
      expectError('(-3)!', MathErrorType.domainError);
      expectError('2.5!', MathErrorType.domainError);
      expectError('(-2) ^ 0.5', MathErrorType.domainError);
      expectError('asin(2)', MathErrorType.domainError);
      expectError('acos(-1.5)', MathErrorType.domainError);
    });

    test('desbordamiento (overflow)', () {
      expectError('171!', MathErrorType.overflow);
      expectError('10 ^ 500', MathErrorType.overflow);
    });

    test('sintaxis incompleta y paréntesis desbalanceados', () {
      expectError('+', MathErrorType.syntaxError);
      expectError('2 + * 3', MathErrorType.syntaxError);
      expectError('1.2.3', MathErrorType.syntaxError);
      expectError('()', MathErrorType.syntaxError);
      expectError('((2 + 3)', MathErrorType.unbalancedParentheses);
      expectError('2 + 3)', MathErrorType.unbalancedParentheses);
    });

    test('autoCloseParentheses permite vista previa en vivo segura', () {
      final preview = expectSuccess('sin(30', autoCloseParentheses: true);
      expect(preview.formatted, '0.5');

      // Paréntesis de cierre sobrantes siguen fallando incluso en preview.
      expectError(
        '2 + 3)',
        MathErrorType.unbalancedParentheses,
        autoCloseParentheses: true,
      );
    });
  });

  group('Formato, magnitud grande y reutilización de notación científica', () {
    test(
      'flag isLargeMagnitude activa reacción sorprendida desde 1,000,000',
      () {
        expect(expectSuccess('999999').isLargeMagnitude, isFalse);
        expect(expectSuccess('1000000').isLargeMagnitude, isTrue);
        expect(expectSuccess('-1000000').isLargeMagnitude, isTrue);
      },
    );

    test('notación científica usa E mayúscula y es re-evaluable', () {
      final huge = expectSuccess('10 ^ 15');
      expect(huge.formatted, '1E15');
      expect(huge.isLargeMagnitude, isTrue);

      final tiny = expectSuccess('10 ^ -7');
      expect(tiny.formatted, '1E-7');
      expect(tiny.isLargeMagnitude, isFalse);

      // Reutilizar el resultado formateado en una nueva operación.
      final reused = expectSuccess('${huge.formatted} * 2');
      expect(reused.formatted, '2E15');
    });

    test(
      'notación científica redondea half-up en vez de truncar y sqrt mantiene alta precisión',
      () {
        // 1.74532925199433E-13 redondea la 10.ª cifra a ...252 (no trunca a ...251).
        final tinySin = expectSuccess('sin(0.00000000001)');
        expect(tinySin.formatted, '1.745329252E-13');

        // Acarreo al redondear 9.99999999995E12 -> 1E13.
        final carry = expectSuccess('9999999999950');
        expect(carry.formatted, '1E13');

        // Identidades con raíces y trigonometría sin ruido residual en pantalla.
        expect(expectSuccess('√(2) ^ 2').formatted, '2');
        expect(expectSuccess('√(3) ^ 2').formatted, '3');
        expect(expectSuccess('√(0.25)').formatted, '0.5');
        expect(expectSuccess('sin(45) ^ 2 + cos(45) ^ 2').formatted, '1');
      },
    );
  });
}
