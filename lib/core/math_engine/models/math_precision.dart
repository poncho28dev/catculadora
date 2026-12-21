import 'package:rational/rational.dart';

/// La fracción interna también puede representar una aproximación decimal.
enum MathPrecision { exact, symbolic, approximate }

/// Para ±√q se conserva q y el signo se toma del valor numérico.
/// Solo se guarda un radicando cuando se conoce exactamente.
typedef ValueOrigin = ({MathPrecision precision, Rational? radicand});
const exactOrigin = (precision: MathPrecision.exact, radicand: null);
const approximateOrigin = (
  precision: MathPrecision.approximate,
  radicand: null,
);
typedef EvaluatedValue = ({Rational value, ValueOrigin origin});

EvaluatedValue exactNumber(Rational value) =>
    (value: value, origin: exactOrigin);
EvaluatedValue approximation(Rational value) =>
    (value: value, origin: approximateOrigin);
