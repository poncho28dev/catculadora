import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rational/rational.dart';

import '../../../../core/math_engine/math_engine.dart';
import '../../../../core/platform/platform.dart';
import '../../../cat_companion/domain/entities/cat_mood.dart';
import '../../../cat_companion/presentation/providers/cat_companion_providers.dart';
import '../../../history/data/history_repository_impl.dart';
import '../../../history/domain/entities/history_entry.dart';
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

  static final RegExp _standaloneNegativeNumberPattern = RegExp(
    r'^[−-](?:\d+(?:\.\d+)?|\.\d+)(?:E[+-]?\d+)?$',
  );

  int _evaluationGeneration = 0;
  Future<HistoryEntry?>? _pendingHistorySave;

  @override
  CalculatorState build() {
    ref.listen(historyDeletionProvider, (_, event) {
      if (event == null || !state.justEvaluated) return;
      if (event.id == null || event.id == state.lastHistoryEntryId) {
        _evaluationGeneration++;
        _pendingHistorySave = null;
        state = state.copyWith(lastHistoryEntryId: null, lastResultNote: null);
      }
    });
    final defaultAngle = ref.read(settingsControllerProvider).defaultAngleUnit;
    return CalculatorState(angleUnit: defaultAngle);
  }

  void inputDigit(String digit) {
    _triggerFeedback(CatHapticType.digit, CatSoundEffect.keyTap);
    _notifyUserInteracted();

    final reset = state.justEvaluated || state.hasError;
    var expr = reset ? '' : state.expression;
    final anchors = reset ? const <ExactValueAnchor>[] : state.exactAnchors;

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

    _updateExpression(expr, anchors: anchors);
  }

  void inputDecimal() {
    _triggerFeedback(CatHapticType.digit, CatSoundEffect.keyTap);
    _notifyUserInteracted();

    final reset = state.justEvaluated || state.hasError;
    final base = reset ? '' : state.expression;
    final anchors = reset ? const <ExactValueAnchor>[] : state.exactAnchors;
    final token = _currentNumberToken(base);

    if (token.contains('.')) {
      return;
    }

    final next = token.isEmpty ? '${base}0.' : '$base.';
    _updateExpression(next, anchors: anchors);
  }

  void inputOperator(String operatorSymbol) {
    _triggerFeedback(CatHapticType.operatorKey, CatSoundEffect.keyTap);
    _notifyUserInteracted();

    if (state.hasError) {
      if (operatorSymbol == '−') {
        _updateExpression('−', anchors: const <ExactValueAnchor>[]);
      }
      return;
    }

    final chained = _prepareBaseForChaining(
      wrapNegative: operatorSymbol == '^',
    );
    var expr = chained.expression;
    final anchors = chained.anchors;

    if (expr.isEmpty) {
      if (operatorSymbol == '−') {
        _updateExpression('−', anchors: const <ExactValueAnchor>[]);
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
      _updateExpression('$expr−', anchors: anchors);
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

    _updateExpression(expr, anchors: anchors);
  }

  void inputPostfix(String symbol) {
    _triggerFeedback(CatHapticType.operatorKey, CatSoundEffect.keyTap);
    _notifyUserInteracted();

    if (state.hasError) {
      return;
    }

    final chained = _prepareBaseForChaining(wrapNegative: symbol == '!');
    final expr = chained.expression;
    final anchors = chained.anchors;
    if (expr.isEmpty) {
      return;
    }

    final lastChar = expr[expr.length - 1];
    if (_binaryOperators.contains(lastChar) || lastChar == '(') {
      return;
    }

    _updateExpression('$expr$symbol', anchors: anchors);
  }

  void inputFunction(String functionName) {
    _triggerFeedback(CatHapticType.operatorKey, CatSoundEffect.keyTap);
    _notifyUserInteracted();

    final reset = state.justEvaluated || state.hasError;
    final base = reset ? '' : state.expression;
    final anchors = reset ? const <ExactValueAnchor>[] : state.exactAnchors;
    final token = functionName == '√' ? '√(' : '$functionName(';
    _updateExpression('$base$token', anchors: anchors);
  }

  void inputConstant(String symbol) {
    _triggerFeedback(CatHapticType.digit, CatSoundEffect.keyTap);
    _notifyUserInteracted();

    final reset = state.justEvaluated || state.hasError;
    final base = reset ? '' : state.expression;
    final anchors = reset ? const <ExactValueAnchor>[] : state.exactAnchors;
    _updateExpression('$base$symbol', anchors: anchors);
  }

  /// Eleva al cuadrado el operando o resultado actual (`^2`).
  ///
  /// Protege bases negativas tras `=` (ej. `-5` -> `(-5)^2 = 25`) o cuando la
  /// expresión completa es un único número negativo (`−5` -> `(−5)^2 = 25`),
  /// manteniendo la precedencia estándar en expresiones compuestas (`10 − 5^2`).
  void inputSquare() {
    _triggerFeedback(CatHapticType.operatorKey, CatSoundEffect.keyTap);
    _notifyUserInteracted();

    if (state.hasError) {
      return;
    }

    final chained = _prepareBaseForChaining(
      wrapNegative: true,
      wrapStandaloneNegative: true,
    );
    final expr = chained.expression;
    final anchors = chained.anchors;
    if (expr.isEmpty) {
      return;
    }

    final lastChar = expr[expr.length - 1];
    if (_binaryOperators.contains(lastChar) || lastChar == '(') {
      return;
    }

    // Agrupar únicamente el operando elevado por la pulsación anterior.
    // El operador manual ^ conserva su asociatividad a la derecha.
    if (_squareGeneration == _evaluationGeneration && expr.endsWith('^2')) {
      final start = _squareBaseStart(expr.substring(0, expr.length - 2));
      final grouped = '${expr.substring(0, start)}(${expr.substring(start)})^2';
      _updateExpression(
        grouped,
        anchors: [for (final a in anchors) a.start >= start ? a.shifted(1) : a],
      );
    } else {
      _updateExpression('$expr^2', anchors: anchors);
    }
    _squareGeneration = _evaluationGeneration;
  }

  int? _squareGeneration;

  int _squareBaseStart(String input) {
    var end = input.length;
    while (end > 0 && '%!'.contains(input[end - 1])) {
      end--;
    }
    if (end > 0 && input[end - 1] == ')') {
      var depth = 0;
      for (var i = end - 1; i >= 0; i--) {
        if (input[i] == ')') depth++;
        if (input[i] == '(' && --depth == 0) {
          final fn = RegExp(
            r'(?:(?:sin|cos|tan)⁻¹|a?sin|a?cos|a?tan|log|ln|√)$',
          ).firstMatch(input.substring(0, i));
          return fn?.start ?? i;
        }
      }
    }
    return RegExp(
          r'(?:[0-9.]+(?:E[+-]?[0-9]+)?|π|pi|e)$',
        ).firstMatch(input.substring(0, end))?.start ??
        0;
  }

  /// Inserta una potencia exponencial con base conocida (`e^(` o `10^(`).
  void inputPowerBase(String baseToken) {
    _triggerFeedback(CatHapticType.operatorKey, CatSoundEffect.keyTap);
    _notifyUserInteracted();

    final reset = state.justEvaluated || state.hasError;
    final base = reset ? '' : state.expression;
    final anchors = reset ? const <ExactValueAnchor>[] : state.exactAnchors;
    _updateExpression('$base$baseToken^(', anchors: anchors);
  }

  void toggleInverseMode() {
    _triggerFeedback(CatHapticType.operatorKey, CatSoundEffect.keyTap);
    _notifyUserInteracted();
    state = state.copyWith(isInverseMode: !state.isInverseMode);
  }

  void inputParenthesis(String paren) {
    _triggerFeedback(CatHapticType.operatorKey, CatSoundEffect.keyTap);
    _notifyUserInteracted();

    final reset = state.justEvaluated || state.hasError;
    final base = reset ? '' : state.expression;
    final anchors = reset ? const <ExactValueAnchor>[] : state.exactAnchors;
    if (paren == ')') {
      final openCount = _countChar(base, '(');
      final closeCount = _countChar(base, ')');
      if (openCount <= closeCount) {
        return;
      }
    }
    _updateExpression('$base$paren', anchors: anchors);
  }

  /// Inserta `(` o `)` de forma inteligente según el contexto de la expresión:
  /// - Cierra con `)` si hay paréntesis abiertos sin cerrar y el último token
  ///   puede cerrar una subexpresión.
  /// - En otro caso abre `(` (compatible con multiplicación implícita, ej. `2(3+4)`).
  void inputSmartParenthesis() {
    _triggerFeedback(CatHapticType.operatorKey, CatSoundEffect.keyTap);
    _notifyUserInteracted();

    final reset = state.justEvaluated || state.hasError;
    final base = reset ? '' : state.expression;
    final anchors = reset ? const <ExactValueAnchor>[] : state.exactAnchors;
    final openCount = _countChar(base, '(');
    final closeCount = _countChar(base, ')');

    if (openCount > closeCount && base.isNotEmpty) {
      final lastChar = base[base.length - 1];
      final canClose = !_binaryOperators.contains(lastChar) && lastChar != '(';
      if (canClose) {
        _updateExpression('$base)', anchors: anchors);
        return;
      }
    }

    _updateExpression('$base(', anchors: anchors);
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

    _updateExpression(next, anchors: state.exactAnchors);
  }

  void clearAll({bool withFeedback = true}) {
    if (withFeedback) {
      _triggerFeedback(CatHapticType.equalsOrClear, CatSoundEffect.keyTap);
      _notifyUserInteracted();
    }
    _evaluationGeneration++;
    _pendingHistorySave = null;
    state = state.copyWith(
      expression: '',
      livePreview: '',
      displayResult: '0',
      lastCompletedExpression: '',
      errorType: null,
      justEvaluated: false,
      lastExactValue: null,
      lastHistoryEntryId: null,
      lastResultNote: null,
      exactAnchors: const <ExactValueAnchor>[],
    );
  }

  void evaluate() {
    if (state.justEvaluated &&
        state.lastExactValue != null &&
        !state.hasError) {
      _triggerFeedback(CatHapticType.equalsOrClear, CatSoundEffect.keyTap);
      _notifyUserInteracted();
      return;
    }
    if (state.expression.trim().isEmpty) {
      _triggerFeedback(CatHapticType.equalsOrClear, CatSoundEffect.keyTap);
      _notifyUserInteracted();
      return;
    }

    final result = _evaluateWithAnchors(
      state.expression,
      anchors: state.exactAnchors,
      autoCloseParentheses: false,
    );

    switch (result) {
      case MathSuccess(
        :final exactValue,
        :final origin,
        :final formatted,
        :final isLargeMagnitude,
      ):
        _triggerFeedback(
          CatHapticType.equalsOrClear,
          CatSoundEffect.equalsChime,
        );
        final evaluatedExpression = state.expression;
        final evaluatedAngle = state.angleUnit;
        final generation = ++_evaluationGeneration;
        state = state.copyWith(
          lastCompletedExpression: '$evaluatedExpression =',
          expression: formatted,
          displayResult: formatted,
          livePreview: '',
          errorType: null,
          justEvaluated: true,
          lastExactValue: exactValue,
          lastOrigin: origin,
          lastHistoryEntryId: null,
          lastResultNote: null,
          exactAnchors: const <ExactValueAnchor>[],
        );

        // Persistencia local asíncrona en historial sin bloquear la UI.
        final saveFuture = _persistEvaluatedEntry(
          generation: generation,
          expression: evaluatedExpression,
          result: formatted,
          exactValue: exactValue,
          origin: origin,
          angleUnit: evaluatedAngle,
        );
        _pendingHistorySave = saveFuture;
        unawaited(saveFuture);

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
          lastHistoryEntryId: null,
          lastResultNote: null,
        );
        ref.read(catReactionBusProvider).emit(const CatCalculationFailed());
    }
  }

  Future<HistoryEntry?> _persistEvaluatedEntry({
    required int generation,
    required String expression,
    required String result,
    required Rational exactValue,
    required ValueOrigin origin,
    required AngleUnit angleUnit,
  }) async {
    try {
      final entry = await ref
          .read(historyControllerProvider.notifier)
          .addEntry(
            expression: expression,
            result: result,
            exactValue: exactValue,
            origin: origin,
            angleUnit: angleUnit,
          );
      if (_evaluationGeneration == generation) {
        state = state.copyWith(lastHistoryEntryId: entry.id);
      }
      return entry;
    } catch (_) {
      return null;
    }
  }

  /// Guarda o actualiza la nota del último resultado recién evaluado tanto en
  /// la pantalla actual como en su registro persistente del historial.
  Future<bool> setLastResultNote(String? rawNote) async {
    if (!state.justEvaluated || state.hasError) return false;
    final generation = _evaluationGeneration;
    final id = state.lastHistoryEntryId ?? (await _pendingHistorySave)?.id;
    if (id == null || generation != _evaluationGeneration) return false;
    final normalized = normalizeHistoryNote(rawNote);
    try {
      await ref
          .read(historyControllerProvider.notifier)
          .updateEntryNote(id, normalized);
    } catch (_) {
      return false;
    }
    if (generation != _evaluationGeneration || state.lastHistoryEntryId != id) {
      return false;
    }
    state = state.copyWith(lastResultNote: normalized);
    return true;
  }

  /// Mantiene sincronizada la nota mostrada en el display si se edita desde
  /// la pantalla de Historial.
  void syncEntryNote(int entryId, String? rawNote) {
    if (state.lastHistoryEntryId != entryId) {
      return;
    }
    state = state.copyWith(lastResultNote: normalizeHistoryNote(rawNote));
  }

  void memoryClear() {
    _triggerFeedback(CatHapticType.operatorKey, CatSoundEffect.keyTap);
    _notifyUserInteracted();
    state = state.copyWith(memoryExactValue: Rational.zero);
  }

  void memoryRecall() {
    _triggerFeedback(CatHapticType.digit, CatSoundEffect.keyTap);
    _notifyUserInteracted();
    final formatted = ref
        .read(mathEngineProvider)
        .formatRational(state.memoryExactValue);
    final reset = state.justEvaluated || state.hasError;
    final base = reset ? '' : state.expression;
    final existingAnchors = reset
        ? const <ExactValueAnchor>[]
        : state.exactAnchors;

    final wrapNegative =
        _isNegativeText(formatted) &&
        base.isNotEmpty &&
        _binaryOperators.contains(base[base.length - 1]);
    final inserted = wrapNegative ? '($formatted)' : formatted;
    final nextExpression = '$base$inserted';
    final anchorStart = wrapNegative ? base.length + 1 : base.length;
    final canAnchor =
        base.isEmpty || !_isNumericLeftBoundaryChar(base[base.length - 1]);
    final nextAnchors = <ExactValueAnchor>[
      ...existingAnchors,
      if (canAnchor)
        ExactValueAnchor(
          start: anchorStart,
          text: formatted,
          value: state.memoryExactValue,
          origin: state.memoryOrigin,
        ),
    ];

    _updateExpression(nextExpression, anchors: nextAnchors);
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
      _updateExpression(state.expression, anchors: state.exactAnchors);
    }
  }

  void reuseResult(
    String result, {
    Rational? exactValue,
    ValueOrigin origin = exactOrigin,
  }) {
    _triggerFeedback(CatHapticType.digit, CatSoundEffect.keyTap);
    _notifyUserInteracted();
    final reset = state.justEvaluated || state.hasError;
    final base = reset ? '' : state.expression;
    final anchors = reset ? const <ExactValueAnchor>[] : state.exactAnchors;
    final wrapNegative =
        _isNegativeText(result) &&
        base.isNotEmpty &&
        _binaryOperators.contains(base[base.length - 1]);
    final inserted = wrapNegative ? '($result)' : result;
    _updateExpression(
      '$base$inserted',
      anchors: [
        ...anchors,
        if (exactValue != null)
          ExactValueAnchor(
            start: base.length + (wrapNegative ? 1 : 0),
            text: result,
            value: exactValue,
            origin: origin,
          ),
      ],
    );
  }

  void reuseExpression(String expression) {
    _triggerFeedback(CatHapticType.digit, CatSoundEffect.keyTap);
    _notifyUserInteracted();
    _updateExpression(expression, anchors: const <ExactValueAnchor>[]);
  }

  void _applyMemoryDelta({required bool add}) {
    _triggerFeedback(CatHapticType.operatorKey, CatSoundEffect.keyTap);
    _notifyUserInteracted();

    Rational? delta;
    ValueOrigin origin = exactOrigin;
    if (state.justEvaluated && state.lastExactValue != null) {
      delta = state.lastExactValue;
      origin = state.lastOrigin;
    } else {
      final source = state.expression.isNotEmpty
          ? state.expression
          : state.displayResult;
      final evaluated = _evaluateWithAnchors(
        source,
        anchors: state.exactAnchors,
        autoCloseParentheses: true,
      );
      if (evaluated is MathSuccess) {
        delta = evaluated.exactValue;
        origin = evaluated.origin;
      }
    }

    if (delta != null) {
      final nextMemory = add
          ? state.memoryExactValue + delta
          : state.memoryExactValue - delta;
      final current = state.memoryOrigin;
      final ValueOrigin nextOrigin;
      if (state.memoryExactValue == Rational.zero && current == exactOrigin) {
        nextOrigin = origin;
      } else if (delta == Rational.zero && origin == exactOrigin) {
        nextOrigin = current;
      } else {
        nextOrigin = current == exactOrigin && origin == exactOrigin
            ? exactOrigin
            : approximateOrigin;
      }
      state = state.copyWith(
        memoryExactValue: nextMemory,
        memoryOrigin: nextOrigin,
      );
    }
  }

  void _updateExpression(
    String nextExpression, {
    required List<ExactValueAnchor> anchors,
  }) {
    _evaluationGeneration++;
    _pendingHistorySave = null;
    if (nextExpression.isEmpty) {
      state = state.copyWith(
        expression: '',
        livePreview: '',
        displayResult: '0',
        lastCompletedExpression: '',
        errorType: null,
        justEvaluated: false,
        lastExactValue: null,
        lastHistoryEntryId: null,
        lastResultNote: null,
        exactAnchors: const <ExactValueAnchor>[],
      );
      return;
    }

    final validAnchors = _pruneAnchors(nextExpression, anchors);
    final previewResult = _evaluateWithAnchors(
      nextExpression,
      anchors: validAnchors,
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
      lastExactValue: null,
      lastHistoryEntryId: null,
      lastResultNote: null,
      exactAnchors: validAnchors,
    );
  }

  ({String expression, List<ExactValueAnchor> anchors})
  _prepareBaseForChaining({
    required bool wrapNegative,
    bool wrapStandaloneNegative = false,
  }) {
    if (state.justEvaluated) {
      final raw = state.displayResult;
      final shouldWrap = wrapNegative && _isNegativeText(raw);
      final wrapped = shouldWrap ? '($raw)' : raw;
      final exact = state.lastExactValue;
      final anchors = exact != null
          ? <ExactValueAnchor>[
              ExactValueAnchor(
                start: shouldWrap ? 1 : 0,
                text: raw,
                value: exact,
                origin: state.lastOrigin,
              ),
            ]
          : const <ExactValueAnchor>[];
      return (expression: wrapped, anchors: anchors);
    }

    final raw = state.expression;
    if (wrapStandaloneNegative &&
        _standaloneNegativeNumberPattern.hasMatch(raw)) {
      final shiftedAnchors = state.exactAnchors
          .map((anchor) => anchor.shifted(1))
          .toList(growable: false);
      return (expression: '($raw)', anchors: shiftedAnchors);
    }

    return (expression: raw, anchors: state.exactAnchors);
  }

  MathResult _evaluateWithAnchors(
    String expression, {
    required List<ExactValueAnchor> anchors,
    required bool autoCloseParentheses,
  }) {
    final validAnchors = _pruneAnchors(expression, anchors);
    if (validAnchors.isEmpty) {
      return ref
          .read(mathEngineProvider)
          .evaluate(
            expression,
            angleUnit: state.angleUnit,
            autoCloseParentheses: autoCloseParentheses,
          );
    }

    final sorted = List<ExactValueAnchor>.of(validAnchors)
      ..sort((a, b) => b.start.compareTo(a.start));
    var rewritten = expression;
    final variables = <String, Rational>{};
    final origins = <String, ValueOrigin>{};
    for (var i = 0; i < sorted.length; i++) {
      final anchor = sorted[i];
      final varName = _anchorVariableName(i);
      rewritten = rewritten.replaceRange(anchor.start, anchor.end, varName);
      variables[varName] = anchor.value;
      origins[varName] = anchor.origin;
    }

    return ref
        .read(mathEngineProvider)
        .evaluate(
          rewritten,
          angleUnit: state.angleUnit,
          autoCloseParentheses: autoCloseParentheses,
          variables: variables,
          origins: origins,
        );
  }

  List<ExactValueAnchor> _pruneAnchors(
    String expression,
    List<ExactValueAnchor> anchors,
  ) {
    if (anchors.isEmpty) {
      return const <ExactValueAnchor>[];
    }
    final valid = <ExactValueAnchor>[];
    for (final anchor in anchors) {
      if (anchor.start < 0 || anchor.end > expression.length) {
        continue;
      }
      if (expression.substring(anchor.start, anchor.end) != anchor.text) {
        continue;
      }
      if (anchor.start > 0 &&
          _isNumericLeftBoundaryChar(expression[anchor.start - 1])) {
        continue;
      }
      if (anchor.end < expression.length &&
          _isNumericRightBoundaryChar(expression[anchor.end])) {
        continue;
      }
      valid.add(anchor);
    }
    return valid;
  }

  String _anchorVariableName(int index) {
    var n = index;
    final suffix = StringBuffer();
    do {
      suffix.writeCharCode(97 + (n % 26));
      n = (n ~/ 26) - 1;
    } while (n >= 0);
    return 'ans$suffix';
  }

  bool _isNegativeText(String text) =>
      text.startsWith('-') || text.startsWith('−');

  bool _isNumericLeftBoundaryChar(String char) {
    final code = char.codeUnitAt(0);
    return (code >= 48 && code <= 57) || char == '.';
  }

  bool _isNumericRightBoundaryChar(String char) {
    final code = char.codeUnitAt(0);
    return (code >= 48 && code <= 57) || char == '.' || char == 'E';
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
