import 'package:catculador/core/math_engine/math_engine.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rational/rational.dart';

void main() {
  const engine = MathEngineService();
  MathSuccess ok(String s) => engine.evaluate(s) as MathSuccess;
  test('Potencias de diez y raíces conservan identidades exactas', () {
    for (var i = 1; i <= 100; i++) {
      for (final n in [i, -i]) {
        expect(
          ok('log(10^($n))').exactValue,
          Rational.fromInt(n),
          reason: 'log $n',
        );
      }
      for (final s in ['√($i)^2', '√($i)×√($i)']) {
        expect(ok(s).exactValue, Rational.fromInt(i), reason: s);
        expect(ok(s).precision, MathPrecision.exact);
      }
      for (final s in ['(√($i)^2)!', 'log(10^$i)!']) {
        expect(ok(s).exactValue, ok('$i!').exactValue, reason: s);
      }
    }
  });
  test('Signos, dominio y diferencias pequeñas', () {
    expect(ok('√((-3)^2)').exactValue, Rational.fromInt(3));
    expect(ok('(-√(2))×√(2)').exactValue, Rational.fromInt(-2));
    expect(ok('1+1E-16-1').exactValue, ok('1E-16').exactValue);
    expect(ok('1E-16').exactValue, isNot(Rational.zero));
    for (final s in ['√(-2)^2', '(1+1E-16)!', 'log(0)']) {
      expect(
        (engine.evaluate(s) as MathError).type,
        MathErrorType.domainError,
        reason: s,
      );
    }
    for (final s in ['1/(log(1000)-3)', '1/(√(2)^2-2)']) {
      expect(
        (engine.evaluate(s) as MathError).type,
        MathErrorType.divisionByZero,
      );
    }
  });
  test('Procedencia de valores', () {
    expect(ok('√(9/4)').precision, MathPrecision.exact);
    expect(ok('√(2)').precision, MathPrecision.symbolic);
    for (final s in ['sin(17)', '1+log(2)', '√(2)×√(3)']) {
      expect(ok(s).precision, MathPrecision.approximate, reason: s);
    }
  });
}
