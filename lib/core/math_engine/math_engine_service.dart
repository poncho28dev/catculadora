import 'package:decimal/decimal.dart';
import 'package:rational/rational.dart';

import 'evaluator/ast_evaluator.dart';
import 'evaluator/number_formatter.dart';
import 'models/angle_unit.dart';
import 'models/math_error.dart';
import 'models/math_precision.dart';
import 'models/math_result.dart';
import 'parser/implicit_multiplication_pass.dart';
import 'parser/input_normalizer.dart';
import 'parser/lexer.dart';
import 'parser/recursive_descent_parser.dart';

/// Fachada principal del motor matemático de Catculador (100 % Dart puro).
///
/// Evalúa expresiones aritméticas y científicas con aritmética decimal exacta
/// y devuelve siempre un [MathResult] sellado sin lanzar excepciones a la UI.
final class MathEngineService {
  const MathEngineService({
    InputNormalizer normalizer = const InputNormalizer(),
    Lexer lexer = const Lexer(),
    ImplicitMultiplicationPass implicitMultiplication =
        const ImplicitMultiplicationPass(),
    AstEvaluator evaluator = const AstEvaluator(),
    NumberFormatter formatter = const NumberFormatter(),
  }) : _normalizer = normalizer,
       _lexer = lexer,
       _implicitMultiplication = implicitMultiplication,
       _evaluator = evaluator,
       _formatter = formatter;

  final InputNormalizer _normalizer;
  final Lexer _lexer;
  final ImplicitMultiplicationPass _implicitMultiplication;
  final AstEvaluator _evaluator;
  final NumberFormatter _formatter;

  /// Evalúa [expression] usando la unidad angular [angleUnit].
  ///
  /// Si [autoCloseParentheses] es `true` (útil para vista previa en vivo),
  /// cierra automáticamente paréntesis abiertos pendientes al final de la cadena.
  /// [variables] permite inyectar valores racionales exactos (ej. encadenamiento
  /// transparente tras `=` o memoria `MR`) sin pérdida de precisión.
  MathResult evaluate(
    String expression, {
    AngleUnit angleUnit = AngleUnit.degrees,
    bool autoCloseParentheses = false,
    Map<String, Rational> variables = const <String, Rational>{},
    Map<String, ValueOrigin> origins = const {},
  }) {
    if (expression.trim().isEmpty) {
      return const MathError(
        type: MathErrorType.emptyExpression,
        messageKey: 'math.error.empty_expression',
        position: 0,
      );
    }

    try {
      final normalized = _normalizer.normalize(expression);
      final rawTokens = _lexer.tokenize(
        normalized,
        variableNames: variables.keys.toSet(),
      );
      final tokens = _implicitMultiplication.apply(rawTokens);
      final parser = RecursiveDescentParser(
        tokens,
        autoCloseParentheses: autoCloseParentheses,
      );
      final ast = parser.parse();
      final computed = _evaluator.evaluateValue(
        ast,
        angleUnit: angleUnit,
        variables: variables,
        origins: origins,
      );
      final value = _evaluator.toFinalDecimal(computed.value);

      return MathSuccess(
        value: value,
        exactValue: computed.value,
        origin: computed.origin,
        formatted: _formatter.format(value),
        isLargeMagnitude: _formatter.isLargeMagnitude(value),
      );
    } on MathEngineException catch (error) {
      return error.toMathError();
    } catch (_) {
      return const MathError(
        type: MathErrorType.syntaxError,
        messageKey: 'math.error.unexpected',
      );
    }
  }

  /// Convierte un [Rational] exacto a su [Decimal] redondeado de presentación.
  Decimal toDisplayDecimal(Rational value) => _evaluator.toFinalDecimal(value);

  /// Formatea un [Rational] exacto para su visualización en pantalla.
  String formatRational(Rational value) =>
      _formatter.format(_evaluator.toFinalDecimal(value));
}
