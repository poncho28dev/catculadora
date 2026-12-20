import 'package:decimal/decimal.dart';

import '../../../../core/math_engine/models/angle_unit.dart';
import '../../../../core/math_engine/models/math_error.dart';
import 'calculator_mode.dart';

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
    Decimal? memoryValue,
  }) : memoryValue = memoryValue ?? Decimal.zero;

  final String expression;
  final String livePreview;
  final String displayResult;
  final String lastCompletedExpression;
  final MathErrorType? errorType;
  final bool justEvaluated;
  final CalculatorMode mode;
  final AngleUnit angleUnit;
  final bool isInverseMode;
  final Decimal memoryValue;

  bool get hasMemory => memoryValue != Decimal.zero;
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
    Decimal? memoryValue,
  }) {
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
      memoryValue: memoryValue ?? this.memoryValue,
    );
  }
}
