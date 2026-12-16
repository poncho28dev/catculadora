import 'package:decimal/decimal.dart';

import '../../../../core/math_engine/models/angle_unit.dart';
import '../../../../core/math_engine/models/math_error.dart';
import 'calculator_mode.dart';

/// Elemento ligero de historial en sesión (el historial SQLite persistente se
/// conectará a este flujo en Fase 4).
final class SessionHistoryItem {
  const SessionHistoryItem({
    required this.expression,
    required this.result,
    required this.angleUnit,
  });

  final String expression;
  final String result;
  final AngleUnit angleUnit;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is SessionHistoryItem &&
            other.expression == expression &&
            other.result == result &&
            other.angleUnit == angleUnit);
  }

  @override
  int get hashCode => Object.hash(expression, result, angleUnit);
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
    Decimal? memoryValue,
    this.recentHistory = const <SessionHistoryItem>[],
  }) : memoryValue = memoryValue ?? Decimal.zero;

  final String expression;
  final String livePreview;
  final String displayResult;
  final String lastCompletedExpression;
  final MathErrorType? errorType;
  final bool justEvaluated;
  final CalculatorMode mode;
  final AngleUnit angleUnit;
  final Decimal memoryValue;
  final List<SessionHistoryItem> recentHistory;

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
    Decimal? memoryValue,
    List<SessionHistoryItem>? recentHistory,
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
      memoryValue: memoryValue ?? this.memoryValue,
      recentHistory: recentHistory ?? this.recentHistory,
    );
  }
}
