import 'package:catculador/core/math_engine/math_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const engine = MathEngineService();
  MathSuccess ok(String s) => engine.evaluate(s) as MathSuccess;
  test('Paridad entera más allá de 53 bits', () {
    final start = BigInt.one << 53;
    for (var i = 0; i < 100; i++) {
      final n = start + BigInt.from(i);
      for (final k in [n, -n]) {
        final value = ok('(-1)^($k)');
        expect(value.formatted, i.isOdd ? '-1' : '1');
        expect(value.precision, MathPrecision.exact);
      }
    }
    expect(
      ok('(-1.0000000000000001)^9007199254740993').exactValue.toDouble(),
      closeTo(-2.461374479642986, 1e-12),
    );
  });
  test('Las potencias diminutas sobreviven al encadenamiento', () {
    expect(ok('10^(-309)*10^308').formatted, '0.1');
    expect(ok('10^(-400)').formatted, '1E-400');
    expect(ok('10^(-1000)').formatted, '1E-1000');
    expect(ok('√(2*10^(-400))^2').formatted, '2E-400');
    expect(ok('10^(-400)*10^300*10^100').formatted, '1');
    for (final s in ['10^500', '10^(-1001)']) {
      expect((engine.evaluate(s) as MathError).type, MathErrorType.overflow);
    }
  });
  test('Tangente a ambos lados de cada asíntota en grados', () {
    for (final n in [-270, -90, 90, 270, 450]) {
      expect(ok('tan($n+1E-15)').formatted, '-5.729577951E16');
      expect(ok('tan($n-1E-15)').formatted, '5.729577951E16');
      expect(
        (engine.evaluate('tan($n)') as MathError).type,
        MathErrorType.domainError,
      );
    }
  });
  test('Logaritmos cerca de uno y con argumentos diminutos', () {
    for (final sign in ['+', '-']) {
      final prefix = sign == '-' ? '-' : '';
      expect(ok('ln(1${sign}1E-20)').formatted, '${prefix}1E-20');
      expect(ok('log(1${sign}1E-20)').formatted, '${prefix}4.342944819E-21');
    }
    expect(
      ok('ln(10^(-400))').exactValue.toDouble(),
      closeTo(-921.0340371976183, 1e-10),
    );
  });
}
