import 'package:decimal/decimal.dart';
import 'package:rational/rational.dart';

import '../../../../core/math_engine/evaluator/ast_evaluator.dart';
import '../../../../core/math_engine/models/angle_unit.dart';
import '../../../../core/math_engine/models/math_error.dart';
import '../../../../core/math_engine/models/math_precision.dart';
import 'calculator_mode.dart';

/// Vincula de forma transparente un fragmento visible en [CalculatorState.expression]
/// (por ejemplo un resultado encadenado tras `=` o un valor recuperado con `MR`)
/// con su [Rational] exacto interno para evitar pérdida de precisión al encadenar.
final class ExactValueAnchor {
  const ExactValueAnchor({
    required this.start,
    required this.text,
    required this.value,
    this.origin = exactOrigin,
  });

  final int start;
  final String text;
  final Rational value;
  final ValueOrigin origin;

  int get end => start + text.length;

  ExactValueAnchor shifted(int delta) {
    return ExactValueAnchor(
      start: start + delta,
      text: text,
      value: value,
      origin: origin,
    );
  }
}

/// Estado inmutable de la calculadora (Dart puro, 0 imports de Flutter).
final class CalculatorState {
  CalculatorState({
    this.expression = '',
    this.livePreview = '',
    this.displayResult = '0',
    this.lastCompletedExpression = '',
    this.errorType,
    this.justEvaluated = false,
    this.mode = CalculatorMode.basic,
    this.angleUnit = AngleUnit.degrees,
    this.isInverseMode = false,
    this.lastExactValue,
    this.lastOrigin = exactOrigin,
    this.memoryOrigin = exactOrigin,
    this.lastHistoryEntryId,
    this.lastResultNote,
    List<ExactValueAnchor> exactAnchors = const <ExactValueAnchor>[],
    Rational? memoryExactValue,
    Decimal? memoryValue,
  }) : exactAnchors = List<ExactValueAnchor>.unmodifiable(exactAnchors),
       memoryExactValue =
           memoryExactValue ?? memoryValue?.toRational() ?? Rational.zero;

  final String expression;
  final String livePreview;
  final String displayResult;
  final String lastCompletedExpression;
  final MathErrorType? errorType;
  final bool justEvaluated;
  final CalculatorMode mode;
  final AngleUnit angleUnit;
  final bool isInverseMode;

  /// Valor interno del último cálculo confirmado con `=`.
  final Rational? lastExactValue;
  final ValueOrigin lastOrigin;
  final ValueOrigin memoryOrigin;

  /// Identificador de la entrada del historial recién guardada para poder
  /// asociarle o editarle una nota directamente desde la calculadora.
  final int? lastHistoryEntryId;

  /// Nota asociada al último resultado evaluado (si existe).
  final String? lastResultNote;

  /// Anclas exactas activas dentro de [expression] para evaluación transparente.
  final List<ExactValueAnchor> exactAnchors;

  /// Valor interno almacenado en la memoria (`M+` / `M−` / `MR`).
  final Rational memoryExactValue;

  /// Vista decimal redondeada de la memoria (compatible con formateo y pruebas).
  Decimal get memoryValue =>
      const AstEvaluator().toFinalDecimal(memoryExactValue);

  bool get hasMemory => memoryExactValue != Rational.zero;
  bool get hasError => errorType != null;

  static const Object _sentinel = Object();

  CalculatorState copyWith({
    String? expression,
    String? livePreview,
    String? displayResult,
    String? lastCompletedExpression,
    Object? errorType = _sentinel,
    bool? justEvaluated,
    CalculatorMode? mode,
    AngleUnit? angleUnit,
    bool? isInverseMode,
    Object? lastExactValue = _sentinel,
    ValueOrigin? lastOrigin,
    ValueOrigin? memoryOrigin,
    Object? lastHistoryEntryId = _sentinel,
    Object? lastResultNote = _sentinel,
    List<ExactValueAnchor>? exactAnchors,
    Rational? memoryExactValue,
    Decimal? memoryValue,
  }) {
    final nextMemoryExact =
        memoryExactValue ?? memoryValue?.toRational() ?? this.memoryExactValue;
    return CalculatorState(
      expression: expression ?? this.expression,
      livePreview: livePreview ?? this.livePreview,
      displayResult: displayResult ?? this.displayResult,
      lastCompletedExpression:
          lastCompletedExpression ?? this.lastCompletedExpression,
      errorType: identical(errorType, _sentinel)
          ? this.errorType
          : errorType as MathErrorType?,
      justEvaluated: justEvaluated ?? this.justEvaluated,
      mode: mode ?? this.mode,
      angleUnit: angleUnit ?? this.angleUnit,
      isInverseMode: isInverseMode ?? this.isInverseMode,
      lastOrigin:
          lastOrigin ??
          (identical(lastExactValue, _sentinel)
              ? this.lastOrigin
              : exactOrigin),
      memoryOrigin:
          memoryOrigin ??
          (memoryExactValue == null && memoryValue == null
              ? this.memoryOrigin
              : exactOrigin),
      lastExactValue: identical(lastExactValue, _sentinel)
          ? this.lastExactValue
          : lastExactValue as Rational?,
      lastHistoryEntryId: identical(lastHistoryEntryId, _sentinel)
          ? this.lastHistoryEntryId
          : lastHistoryEntryId as int?,
      lastResultNote: identical(lastResultNote, _sentinel)
          ? this.lastResultNote
          : lastResultNote as String?,
      exactAnchors: exactAnchors ?? this.exactAnchors,
      memoryExactValue: nextMemoryExact,
    );
  }
}
