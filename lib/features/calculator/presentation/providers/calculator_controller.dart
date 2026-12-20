import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/math_engine/math_engine.dart';
import '../../../../core/platform/platform.dart';
import '../../../cat_companion/domain/entities/cat_mood.dart';
import '../../../cat_companion/presentation/providers/cat_companion_providers.dart';
import '../../../history/presentation/providers/history_providers.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../domain/entities/calculator_mode.dart';
import '../../domain/entities/calculator_state.dart';
import '../../domain/usecases/format_display_number_usecase.dart';

final mathEngineProvider = Provider<MathEngineService>((ref) {
  return const MathEngineService();
});

final formatDisplayNumberUseCaseProvider = Provider<FormatDisplayNumberUseCase>(
  (ref) => const FormatDisplayNumberUseCase(),
);

/// Controlador principal de la calculadora (Básico / Científico + Memoria).
///
/// Evalúa de forma síncrona y pura con [MathEngineService] y notifica a la
/// mascota mediante [catReactionBusProvider] de forma totalmente desacoplada.
final class CalculatorController extends Notifier<CalculatorState> {
  static const List<String> _functionTokens = <String>[
    'asin(',
    'acos(',
    'atan(',
    '10^(',
    'e^(',
    'sin(',
    'cos(',
    'tan(',
    'log(',
    'ln(',
    '√(',
  ];

  static const Set<String> _binaryOperators = <String>{'+', '−', '×', '÷', '^'};

  @override
  CalculatorState build() {
    final defaultAngle = ref.read(settingsControllerProvider).defaultAngleUnit;
    return CalculatorState(angleUnit: defaultAngle);
  }

  void inputDigit(String digit) {
    _triggerFeedback(CatHapticType.digit, CatSoundEffect.keyTap);
    _notifyUserInteracted();

    var expr = state.justEvaluated || state.hasError ? '' : state.expression;

    if (digit == '00') {
      final token = _currentNumberToken(expr);
      if (token.isEmpty || token == '0') {
        if (token.isEmpty) {
          expr = '${expr}0';
        }
      } else {
        expr = '${expr}00';
      }
    } else {
      final token = _currentNumberToken(expr);
      if (token == '0') {
        expr = '${expr.substring(0, expr.length - 1)}$digit';
      } else {
        expr = '$expr$digit';
      }
    }

    _updateExpression(expr);
  }

  void inputDecimal() {
    _triggerFeedback(CatHapticType.digit, CatSoundEffect.keyTap);
    _notifyUserInteracted();

    final base = state.justEvaluated || state.hasError ? '' : state.expression;
    final token = _currentNumberToken(base);

    if (token.contains('.')) {
      return;
    }

    final next = token.isEmpty ? '${base}0.' : '$base.';
    _updateExpression(next);
  }

  void inputOperator(String operatorSymbol) {
    _triggerFeedback(CatHapticType.operatorKey, CatSoundEffect.keyTap);
    _notifyUserInteracted();

    if (state.hasError) {
      if (operatorSymbol == '−') {
        _updateExpression('−');
      }
      return;
    }

    var expr = state.justEvaluated ? state.displayResult : state.expression;

    if (expr.isEmpty) {
      if (operatorSymbol == '−') {
        _updateExpression('−');
      }
      return;
    }

    final lastChar = expr[expr.length - 1];

    // Permitir signo menos unario tras `(`, `×`, `÷`, `^`.
    if (operatorSymbol == '−' &&
        (lastChar == '(' ||
            lastChar == '×' ||
            lastChar == '÷' ||
            lastChar == '^')) {
      _updateExpression('$expr−');
      return;
    }

    if (lastChar == '(') {
      return;
    }

    if (_binaryOperators.contains(lastChar)) {
      if (expr.length == 1 && lastChar == '−') {
        return;
      }
      expr = '${expr.substring(0, expr.length - 1)}$operatorSymbol';
    } else {
      expr = '$expr$operatorSymbol';
    }

    _updateExpression(expr);
  }

  void inputPostfix(String symbol) {
    _triggerFeedback(CatHapticType.operatorKey, CatSoundEffect.keyTap);
    _notifyUserInteracted();

    if (state.hasError) {
      return;
    }

    final expr = state.justEvaluated ? state.displayResult : state.expression;
    if (expr.isEmpty) {
      return;
    }

    final lastChar = expr[expr.length - 1];
    if (_binaryOperators.contains(lastChar) || lastChar == '(') {
      return;
    }

    _updateExpression('$expr$symbol');
  }

  void inputFunction(String functionName) {
    _triggerFeedback(CatHapticType.operatorKey, CatSoundEffect.keyTap);
    _notifyUserInteracted();

    final base = state.justEvaluated || state.hasError ? '' : state.expression;
    final token = functionName == '√' ? '√(' : '$functionName(';
    _updateExpression('$base$token');
  }

  void inputConstant(String symbol) {
    _triggerFeedback(CatHapticType.digit, CatSoundEffect.keyTap);
    _notifyUserInteracted();

    final base = state.justEvaluated || state.hasError ? '' : state.expression;
    _updateExpression('$base$symbol');
  }

  /// Eleva al cuadrado el operando o resultado actual (`^2`).
  void inputSquare() {
    _triggerFeedback(CatHapticType.operatorKey, CatSoundEffect.keyTap);
    _notifyUserInteracted();

    if (state.hasError) {
      return;
    }

    final expr = state.justEvaluated ? state.displayResult : state.expression;
    if (expr.isEmpty) {
      return;
    }

    final lastChar = expr[expr.length - 1];
    if (_binaryOperators.contains(lastChar) || lastChar == '(') {
      return;
    }

    _updateExpression('$expr^2');
  }

  /// Inserta una potencia exponencial con base conocida (`e^(` o `10^(`).
  void inputPowerBase(String baseToken) {
    _triggerFeedback(CatHapticType.operatorKey, CatSoundEffect.keyTap);
    _notifyUserInteracted();

    final base = state.justEvaluated || state.hasError ? '' : state.expression;
    _updateExpression('$base$baseToken^(');
  }

  void toggleInverseMode() {
    _triggerFeedback(CatHapticType.operatorKey, CatSoundEffect.keyTap);
    _notifyUserInteracted();
    state = state.copyWith(isInverseMode: !state.isInverseMode);
  }

  void inputParenthesis(String paren) {
    _triggerFeedback(CatHapticType.operatorKey, CatSoundEffect.keyTap);
    _notifyUserInteracted();

    final base = state.justEvaluated || state.hasError ? '' : state.expression;
    if (paren == ')') {
      final openCount = _countChar(base, '(');
      final closeCount = _countChar(base, ')');
      if (openCount <= closeCount) {
        return;
      }
    }
    _updateExpression('$base$paren');
  }

  /// Inserta `(` o `)` de forma inteligente según el contexto de la expresión:
  /// - Cierra con `)` si hay paréntesis abiertos sin cerrar y el último token
  ///   puede cerrar una subexpresión.
  /// - En otro caso abre `(` (compatible con multiplicación implícita, ej. `2(3+4)`).
  void inputSmartParenthesis() {
    _triggerFeedback(CatHapticType.operatorKey, CatSoundEffect.keyTap);
    _notifyUserInteracted();

    final base = state.justEvaluated || state.hasError ? '' : state.expression;
    final openCount = _countChar(base, '(');
    final closeCount = _countChar(base, ')');

    if (openCount > closeCount && base.isNotEmpty) {
      final lastChar = base[base.length - 1];
      final canClose = !_binaryOperators.contains(lastChar) && lastChar != '(';
      if (canClose) {
        _updateExpression('$base)');
        return;
      }
    }

    _updateExpression('$base(');
  }

  void deleteLast() {
    _triggerFeedback(CatHapticType.operatorKey, CatSoundEffect.keyTap);
    _notifyUserInteracted();

    if (state.hasError || state.justEvaluated) {
      clearAll(withFeedback: false);
      return;
    }

    if (state.expression.isEmpty) {
      return;
    }

    var next = state.expression;
    var removedFunction = false;
    for (final fnToken in _functionTokens) {
      if (next.endsWith(fnToken)) {
        next = next.substring(0, next.length - fnToken.length);
        removedFunction = true;
        break;
      }
    }

    if (!removedFunction) {
      next = next.substring(0, next.length - 1);
    }

    _updateExpression(next);
  }

  void clearAll({bool withFeedback = true}) {
    if (withFeedback) {
      _triggerFeedback(CatHapticType.equalsOrClear, CatSoundEffect.keyTap);
      _notifyUserInteracted();
    }
    state = state.copyWith(
      expression: '',
      livePreview: '',
      displayResult: '0',
      lastCompletedExpression: '',
      errorType: null,
      justEvaluated: false,
    );
  }

  void evaluate() {
    if (state.expression.trim().isEmpty) {
      _triggerFeedback(CatHapticType.equalsOrClear, CatSoundEffect.keyTap);
      _notifyUserInteracted();
      return;
    }

    final engine = ref.read(mathEngineProvider);
    final result = engine.evaluate(
      state.expression,
      angleUnit: state.angleUnit,
    );

    switch (result) {
      case MathSuccess(:final formatted, :final isLargeMagnitude):
        _triggerFeedback(
          CatHapticType.equalsOrClear,
          CatSoundEffect.equalsChime,
        );
        final evaluatedExpression = state.expression;
        final evaluatedAngle = state.angleUnit;
        state = state.copyWith(
          lastCompletedExpression: '$evaluatedExpression =',
          expression: formatted,
          displayResult: formatted,
          livePreview: '',
          errorType: null,
          justEvaluated: true,
        );

        // Persistencia local asíncrona en historial sin bloquear la UI.
        unawaited(
          ref
              .read(historyControllerProvider.notifier)
              .addEntry(
                expression: evaluatedExpression,
                result: formatted,
                angleUnit: evaluatedAngle,
              ),
        );

        // Emisión asíncrona no bloqueante hacia la mascota.
        ref
            .read(catReactionBusProvider)
            .emit(CatCalculationSucceeded(isLargeMagnitude: isLargeMagnitude));

      case MathError(:final type):
        _triggerFeedback(CatHapticType.error, CatSoundEffect.errorSoft);
        state = state.copyWith(
          errorType: type,
          livePreview: '',
          justEvaluated: false,
        );
        ref.read(catReactionBusProvider).emit(const CatCalculationFailed());
    }
  }

  void memoryClear() {
    _triggerFeedback(CatHapticType.operatorKey, CatSoundEffect.keyTap);
    _notifyUserInteracted();
    state = state.copyWith(memoryValue: Decimal.zero);
  }

  void memoryRecall() {
    _triggerFeedback(CatHapticType.digit, CatSoundEffect.keyTap);
    _notifyUserInteracted();
    final formatted = const NumberFormatter().format(state.memoryValue);
    final base = state.justEvaluated || state.hasError ? '' : state.expression;
    _updateExpression('$base$formatted');
  }

  void memoryAdd() => _applyMemoryDelta(add: true);

  void memorySubtract() => _applyMemoryDelta(add: false);

  void toggleMode() {
    _triggerFeedback(CatHapticType.operatorKey, CatSoundEffect.keyTap);
    _notifyUserInteracted();
    final nextMode = state.mode == CalculatorMode.basic
        ? CalculatorMode.scientific
        : CalculatorMode.basic;
    state = state.copyWith(mode: nextMode);
  }

  void setMode(CalculatorMode mode) {
    if (state.mode == mode) {
      return;
    }
    state = state.copyWith(mode: mode);
  }

  void toggleAngleUnit() {
    _triggerFeedback(CatHapticType.operatorKey, CatSoundEffect.keyTap);
    _notifyUserInteracted();
    final nextAngle = state.angleUnit == AngleUnit.degrees
        ? AngleUnit.radians
        : AngleUnit.degrees;
    state = state.copyWith(angleUnit: nextAngle);
    if (state.expression.isNotEmpty && !state.justEvaluated) {
      _updateExpression(state.expression);
    }
  }

  void reuseResult(String result) {
    _triggerFeedback(CatHapticType.digit, CatSoundEffect.keyTap);
    _notifyUserInteracted();
    final base = state.justEvaluated || state.hasError ? '' : state.expression;
    _updateExpression('$base$result');
  }

  void reuseExpression(String expression) {
    _triggerFeedback(CatHapticType.digit, CatSoundEffect.keyTap);
    _notifyUserInteracted();
    _updateExpression(expression);
  }

  void _applyMemoryDelta({required bool add}) {
    _triggerFeedback(CatHapticType.operatorKey, CatSoundEffect.keyTap);
    _notifyUserInteracted();

    final source = state.expression.isNotEmpty
        ? state.expression
        : state.displayResult;
    final evaluated = ref
        .read(mathEngineProvider)
        .evaluate(
          source,
          angleUnit: state.angleUnit,
          autoCloseParentheses: true,
        );

    if (evaluated is MathSuccess) {
      final nextMemory = add
          ? state.memoryValue + evaluated.value
          : state.memoryValue - evaluated.value;
      state = state.copyWith(memoryValue: nextMemory);
    }
  }

  void _updateExpression(String nextExpression) {
    if (nextExpression.isEmpty) {
      state = state.copyWith(
        expression: '',
        livePreview: '',
        displayResult: '0',
        lastCompletedExpression: '',
        errorType: null,
        justEvaluated: false,
      );
      return;
    }

    final previewResult = ref
        .read(mathEngineProvider)
        .evaluate(
          nextExpression,
          angleUnit: state.angleUnit,
          autoCloseParentheses: true,
        );

    final previewText = switch (previewResult) {
      MathSuccess(:final formatted) when formatted != nextExpression =>
        formatted,
      _ => '',
    };

    state = state.copyWith(
      expression: nextExpression,
      livePreview: previewText,
      lastCompletedExpression: '',
      errorType: null,
      justEvaluated: false,
    );
  }

  String _currentNumberToken(String expression) {
    var index = expression.length - 1;
    while (index >= 0) {
      final char = expression[index];
      final code = char.codeUnitAt(0);
      final isDigitOrDot = (code >= 48 && code <= 57) || char == '.';
      if (!isDigitOrDot) {
        break;
      }
      index--;
    }
    return expression.substring(index + 1);
  }

  int _countChar(String text, String char) {
    var count = 0;
    for (var i = 0; i < text.length; i++) {
      if (text[i] == char) {
        count++;
      }
    }
    return count;
  }

  void _notifyUserInteracted() {
    ref.read(catReactionBusProvider).emit(const CatUserInteracted());
  }

  void _triggerFeedback(CatHapticType haptic, CatSoundEffect sound) {
    final settings = ref.read(settingsControllerProvider);
    final resolvedSound = sound == CatSoundEffect.keyTap
        ? CatSoundEffect.forKeyStyle(settings.effectiveKeySoundStyle)
        : sound;
    unawaited(
      ref
          .read(hapticServiceProvider)
          .trigger(haptic, enabled: settings.hapticsEnabled),
    );
    unawaited(
      ref
          .read(soundServiceProvider)
          .play(resolvedSound, enabled: settings.soundEnabled),
    );
  }
}

final calculatorControllerProvider =
    NotifierProvider<CalculatorController, CalculatorState>(
      CalculatorController.new,
    );
