import 'package:catculador/core/math_engine/math_engine.dart';
import 'package:catculador/core/platform/platform.dart';
import 'package:catculador/features/calculator/domain/entities/calculator_mode.dart';
import 'package:catculador/features/calculator/domain/usecases/format_display_number_usecase.dart';
import 'package:catculador/features/calculator/presentation/providers/calculator_controller.dart';
import 'package:catculador/features/cat_companion/domain/entities/cat_mood.dart';
import 'package:catculador/features/cat_companion/presentation/providers/cat_companion_providers.dart';
import 'package:catculador/features/history/presentation/providers/history_providers.dart';
import 'package:catculador/features/settings/domain/entities/number_grouping_style.dart';
import 'package:catculador/features/settings/presentation/providers/settings_providers.dart';
import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final class _NoopHapticService implements HapticService {
  @override
  Future<void> trigger(CatHapticType type, {required bool enabled}) async {}
}

final class _RecordingSoundService implements SoundService {
  final List<CatSoundEffect> played = <CatSoundEffect>[];

  @override
  Future<void> play(CatSoundEffect effect, {required bool enabled}) async {
    if (enabled) {
      played.add(effect);
    }
  }

  @override
  Future<void> dispose() async {}
}

void main() {
  ProviderContainer createContainer({SoundService? soundService}) {
    return ProviderContainer(
      overrides: [
        hapticServiceProvider.overrideWithValue(_NoopHapticService()),
        soundServiceProvider.overrideWithValue(
          soundService ?? _RecordingSoundService(),
        ),
      ],
    );
  }

  test('Raíz tras igual, MR e historial', () async {
    final c = createContainer();
    addTearDown(c.dispose);
    final ctrl = c.read(calculatorControllerProvider.notifier);
    ctrl
      ..reuseExpression('√(2)')
      ..evaluate();
    final entry = (await c.read(historyRepositoryProvider).getEntries()).first;
    ctrl.memoryAdd();
    void checkSquare() {
      ctrl
        ..inputSquare()
        ..evaluate()
        ..inputOperator('−')
        ..inputDigit('2')
        ..evaluate();
      expect(c.read(calculatorControllerProvider).displayResult, '0');
    }

    checkSquare();
    ctrl
      ..clearAll()
      ..memoryRecall();
    checkSquare();
    ctrl.reuseResult(
      entry.result,
      exactValue: entry.exactValue,
      origin: entry.origin,
    );
    checkSquare();
  });
  test('x² agrupa el último operando y conserva las potencias manuales', () {
    final c = createContainer();
    addTearDown(c.dispose);
    final ctrl = c.read(calculatorControllerProvider.notifier);
    for (final pair in [
      ('3', '6561'),
      ('2+3', '6563'),
      ('2×(1+2)', '13122'),
      ('−3', '6561'),
    ]) {
      ctrl
        ..reuseExpression(pair.$1)
        ..inputSquare()
        ..inputSquare()
        ..inputSquare()
        ..evaluate();
      expect(c.read(calculatorControllerProvider).displayResult, pair.$2);
    }
    ctrl
      ..reuseExpression('2+sin⁻¹(0.5)')
      ..inputSquare()
      ..inputSquare()
      ..evaluate();
    expect(c.read(calculatorControllerProvider).displayResult, '810002');
    ctrl
      ..reuseExpression('2^3^2')
      ..evaluate();
    expect(c.read(calculatorControllerProvider).displayResult, '512');
    ctrl
      ..reuseExpression('1÷3')
      ..evaluate()
      ..inputSquare()
      ..inputSquare()
      ..inputOperator('×')
      ..inputDigit('8')
      ..inputDigit('1')
      ..evaluate();
    expect(c.read(calculatorControllerProvider).displayResult, '1');
  });
  for (final all in [false, true]) {
    test('borrar el registro desvincula la nota (vaciar: $all)', () async {
      final c = createContainer();
      addTearDown(c.dispose);
      final ctrl = c.read(calculatorControllerProvider.notifier);
      final history = c.read(historyControllerProvider.notifier);
      ctrl
        ..inputDigit('3')
        ..evaluate();
      expect(await ctrl.setLastResultNote('viaje'), isTrue);
      final id = c.read(calculatorControllerProvider).lastHistoryEntryId!;
      if (all) {
        await history.clearAll();
      } else {
        await history.deleteEntry(id);
      }
      expect(await ctrl.setLastResultNote('sin registro'), isFalse);
      final state = c.read(calculatorControllerProvider);
      expect(state.lastResultNote, isNull);
      expect(state.lastHistoryEntryId, isNull);
      expect(state.displayResult, '3');
      expect(await c.read(historyControllerProvider.future), isEmpty);
    });
  }
  group('FormatDisplayNumberUseCase (5 estilos configurables)', () {
    const formatter = FormatDisplayNumberUseCase();

    test(
      'soporta coma/punto, punto/coma, espacio/punto, espacio/coma y sin separador',
      () {
        expect(formatter('1234567.89'), '1,234,567.89');
        expect(
          formatter('1234567.89', style: NumberGroupingStyle.dotComma),
          '1.234.567,89',
        );
        expect(
          formatter('1234567.89', style: NumberGroupingStyle.spaceDot),
          '1 234 567.89',
        );
        expect(
          formatter('1234567.89', style: NumberGroupingStyle.spaceComma),
          '1 234 567,89',
        );
        expect(
          formatter('1234567.89', style: NumberGroupingStyle.none),
          '1234567.89',
        );
        expect(
          formatter('-1000', style: NumberGroupingStyle.dotComma),
          '-1.000',
        );
        expect(formatter('1.25E15'), '1.25E15');
        expect(
          formatter('1.25E15', style: NumberGroupingStyle.dotComma),
          '1,25E15',
        );
      },
    );
  });

  group('CalculatorController', () {
    test(
      'evalúa 0.1 + 0.2 == 0.3 con vista previa, encadenamiento e historial',
      () async {
        final container = createContainer();
        addTearDown(container.dispose);

        final ctrl = container.read(calculatorControllerProvider.notifier);
        ctrl
          ..inputDigit('0')
          ..inputDecimal()
          ..inputDigit('1')
          ..inputOperator('+')
          ..inputDigit('0')
          ..inputDecimal()
          ..inputDigit('2');

        expect(container.read(calculatorControllerProvider).livePreview, '0.3');

        ctrl.evaluate();
        final state = container.read(calculatorControllerProvider);
        expect(state.displayResult, '0.3');
        expect(state.lastCompletedExpression, '0.1+0.2 =');
        expect(state.justEvaluated, isTrue);
        await container.read(historyControllerProvider.future);
        final history = await container
            .read(historyRepositoryProvider)
            .getEntries();
        expect(history.single.result, '0.3');

        // Encadenar operación sobre el resultado previo.
        ctrl
          ..inputOperator('+')
          ..inputDigit('0')
          ..inputDecimal()
          ..inputDigit('7')
          ..evaluate();
        expect(container.read(calculatorControllerProvider).displayResult, '1');
      },
    );

    test('borra tokens de función completos (sin() en un solo DEL)', () {
      final container = createContainer();
      addTearDown(container.dispose);

      final ctrl = container.read(calculatorControllerProvider.notifier);
      ctrl
        ..inputDigit('2')
        ..inputFunction('sin');
      expect(container.read(calculatorControllerProvider).expression, '2sin(');

      ctrl.deleteLast();
      expect(container.read(calculatorControllerProvider).expression, '2');
    });

    test('alterna modo científico y unidad angular DEG/RAD', () {
      final container = createContainer();
      addTearDown(container.dispose);

      final ctrl = container.read(calculatorControllerProvider.notifier);
      expect(
        container.read(calculatorControllerProvider).mode,
        CalculatorMode.basic,
      );

      ctrl.toggleMode();
      expect(
        container.read(calculatorControllerProvider).mode,
        CalculatorMode.scientific,
      );

      ctrl
        ..inputFunction('sin')
        ..inputDigit('3')
        ..inputDigit('0')
        ..inputParenthesis(')')
        ..evaluate();
      expect(container.read(calculatorControllerProvider).displayResult, '0.5');

      ctrl
        ..toggleAngleUnit()
        ..clearAll()
        ..inputFunction('sin')
        ..inputConstant('π')
        ..inputOperator('÷')
        ..inputDigit('2')
        ..inputParenthesis(')')
        ..evaluate();
      expect(
        container.read(calculatorControllerProvider).angleUnit,
        AngleUnit.radians,
      );
      expect(container.read(calculatorControllerProvider).displayResult, '1');
    });

    test('gestiona memoria exacta MC, MR, M+, M−', () {
      final container = createContainer();
      addTearDown(container.dispose);

      final ctrl = container.read(calculatorControllerProvider.notifier);
      ctrl
        ..inputDigit('1')
        ..inputDigit('5')
        ..memoryAdd();
      expect(
        container.read(calculatorControllerProvider).memoryValue,
        Decimal.fromInt(15),
      );
      expect(container.read(calculatorControllerProvider).hasMemory, isTrue);

      ctrl
        ..clearAll()
        ..inputDigit('4')
        ..memorySubtract();
      expect(
        container.read(calculatorControllerProvider).memoryValue,
        Decimal.fromInt(11),
      );

      ctrl
        ..clearAll()
        ..memoryRecall();
      expect(container.read(calculatorControllerProvider).expression, '11');

      ctrl.memoryClear();
      expect(container.read(calculatorControllerProvider).hasMemory, isFalse);
    });

    test(
      'emite reacciones desacopladas a la mascota en error y magnitud grande',
      () async {
        final container = createContainer();
        addTearDown(container.dispose);

        // Monta el controlador de mascota para escuchar el bus.
        expect(container.read(catCompanionControllerProvider), CatMood.happy);

        final ctrl = container.read(calculatorControllerProvider.notifier);

        // División entre cero -> mascota confundida.
        ctrl
          ..inputDigit('5')
          ..inputOperator('÷')
          ..inputDigit('0')
          ..evaluate();
        await Future<void>.delayed(Duration.zero);
        expect(
          container.read(calculatorControllerProvider).errorType,
          MathErrorType.divisionByZero,
        );
        expect(
          container.read(catCompanionControllerProvider),
          CatMood.confused,
        );

        // Resultado grande (>= 1,000,000) -> mascota sorprendida.
        ctrl
          ..clearAll()
          ..inputDigit('1')
          ..inputDigit('0')
          ..inputOperator('^')
          ..inputDigit('7')
          ..evaluate();
        await Future<void>.delayed(Duration.zero);
        expect(
          container.read(catCompanionControllerProvider),
          CatMood.surprised,
        );
      },
    );

    test(
      'dispara sonido de tecla en cada pulsación consecutiva cuando está activo',
      () {
        final soundRecorder = _RecordingSoundService();
        final container = createContainer(soundService: soundRecorder);
        addTearDown(container.dispose);

        container
            .read(settingsControllerProvider.notifier)
            .setSoundEnabled(true);
        final ctrl = container.read(calculatorControllerProvider.notifier);

        ctrl
          ..evaluate()
          ..inputDigit('1')
          ..inputDigit('2')
          ..inputOperator('+')
          ..inputDigit('3')
          ..evaluate();

        expect(
          soundRecorder.played,
          equals(<CatSoundEffect>[
            CatSoundEffect.keyTap,
            CatSoundEffect.keyTap,
            CatSoundEffect.keyTap,
            CatSoundEffect.keyTap,
            CatSoundEffect.keyTap,
            CatSoundEffect.equalsChime,
          ]),
        );
      },
    );

    test(
      'paréntesis inteligente ( ) abre, cierra, anida y permite multiplicación implícita',
      () {
        final container = createContainer();
        addTearDown(container.dispose);

        final ctrl = container.read(calculatorControllerProvider.notifier);

        // (2 + 3) × 4 = 20
        ctrl
          ..inputSmartParenthesis()
          ..inputDigit('2')
          ..inputOperator('+')
          ..inputDigit('3')
          ..inputSmartParenthesis()
          ..inputOperator('×')
          ..inputDigit('4');
        expect(
          container.read(calculatorControllerProvider).expression,
          '(2+3)×4',
        );
        ctrl.evaluate();
        expect(
          container.read(calculatorControllerProvider).displayResult,
          '20',
        );

        // Multiplicación implícita y anidación: 2(3+(4×1)) = 14
        ctrl
          ..inputDigit('2')
          ..inputSmartParenthesis()
          ..inputDigit('3')
          ..inputOperator('+')
          ..inputSmartParenthesis()
          ..inputDigit('4')
          ..inputOperator('×')
          ..inputDigit('1')
          ..inputSmartParenthesis()
          ..inputSmartParenthesis();
        expect(
          container.read(calculatorControllerProvider).expression,
          '2(3+(4×1))',
        );
        ctrl.evaluate();
        expect(
          container.read(calculatorControllerProvider).displayResult,
          '14',
        );
      },
    );

    test(
      'modo INV: inputSquare, inputPowerBase (eˣ, 10ˣ) y borrado atómico de tokens inversos',
      () {
        final container = createContainer();
        addTearDown(container.dispose);

        final ctrl = container.read(calculatorControllerProvider.notifier);

        expect(
          container.read(calculatorControllerProvider).isInverseMode,
          isFalse,
        );
        ctrl.toggleInverseMode();
        expect(
          container.read(calculatorControllerProvider).isInverseMode,
          isTrue,
        );

        // 5^2 = 25
        ctrl
          ..inputDigit('5')
          ..inputSquare()
          ..evaluate();
        expect(
          container.read(calculatorControllerProvider).displayResult,
          '25',
        );

        // 10^(3) = 1000
        ctrl
          ..inputPowerBase('10')
          ..inputDigit('3')
          ..inputSmartParenthesis()
          ..evaluate();
        expect(
          container.read(calculatorControllerProvider).displayResult,
          '1000',
        );

        // e^(0) = 1
        ctrl
          ..inputPowerBase('e')
          ..inputDigit('0')
          ..inputSmartParenthesis()
          ..evaluate();
        expect(container.read(calculatorControllerProvider).displayResult, '1');

        // Borrar elimina 'asin(' en una sola pulsación.
        ctrl
          ..clearAll()
          ..inputFunction('asin')
          ..deleteLast();
        expect(
          container.read(calculatorControllerProvider).expression,
          isEmpty,
        );
      },
    );

    test(
      'doble igual e historial conservan fracciones y notación científica',
      () async {
        final container = createContainer();
        addTearDown(container.dispose);
        final ctrl = container.read(calculatorControllerProvider.notifier);
        for (final pair in [
          ('1÷3', '×3', '1'),
          ('1000000000005', '−1000000000000', '5'),
        ]) {
          ctrl
            ..reuseExpression(pair.$1)
            ..evaluate()
            ..evaluate();
          final entry =
              (await container.read(historyRepositoryProvider).getEntries())
                  .first;
          expect(entry.exactValue, isNotNull);
          expect(
            container.read(calculatorControllerProvider).lastExactValue,
            entry.exactValue,
          );
          ctrl
            ..reuseResult(entry.result, exactValue: entry.exactValue)
            ..inputOperator(pair.$2[0]);
          for (final digit in pair.$2.substring(1).split('')) {
            ctrl.inputDigit(digit);
          }
          ctrl.evaluate();
          expect(
            container.read(calculatorControllerProvider).displayResult,
            pair.$3,
          );
        }
      },
    );
    test(
      'mantiene precisión racional exacta de forma transparente en operaciones encadenadas y memoria',
      () {
        final container = createContainer();
        addTearDown(container.dispose);

        final ctrl = container.read(calculatorControllerProvider.notifier);

        // 1 ÷ 3 = -> × 3 = debe dar exactamente 1 (y vista previa 1).
        ctrl
          ..inputDigit('1')
          ..inputOperator('÷')
          ..inputDigit('3')
          ..evaluate();
        expect(
          container.read(calculatorControllerProvider).displayResult,
          '0.333333333333333',
        );
        ctrl
          ..inputOperator('×')
          ..inputDigit('3');
        expect(
          container.read(calculatorControllerProvider).expression,
          '0.333333333333333×3',
        );
        expect(container.read(calculatorControllerProvider).livePreview, '1');
        ctrl.evaluate();
        expect(container.read(calculatorControllerProvider).displayResult, '1');

        // 1 ÷ 7 = -> × 7 = debe dar exactamente 1.
        ctrl
          ..inputDigit('1')
          ..inputOperator('÷')
          ..inputDigit('7')
          ..evaluate()
          ..inputOperator('×')
          ..inputDigit('7')
          ..evaluate();
        expect(container.read(calculatorControllerProvider).displayResult, '1');

        // Notación científica grande: (10^12 + 5) = -> − 10^12 = debe dar 5.
        ctrl
          ..inputDigit('1')
          ..inputDigit('0')
          ..inputOperator('^')
          ..inputDigit('1')
          ..inputDigit('2')
          ..inputOperator('+')
          ..inputDigit('5')
          ..evaluate();
        expect(
          container.read(calculatorControllerProvider).displayResult,
          '1E12',
        );
        ctrl
          ..inputOperator('−')
          ..inputDigit('1')
          ..inputDigit('0')
          ..inputOperator('^')
          ..inputDigit('1')
          ..inputDigit('2')
          ..evaluate();
        expect(container.read(calculatorControllerProvider).displayResult, '5');

        // √(2) = -> x² = debe dar exactamente 2.
        ctrl
          ..inputFunction('√')
          ..inputDigit('2')
          ..inputParenthesis(')')
          ..evaluate()
          ..inputSquare()
          ..evaluate();
        expect(container.read(calculatorControllerProvider).displayResult, '2');

        // Memoria exacta: 1 ÷ 3 = -> M+ -> AC -> 3 × MR = -> 1.
        ctrl
          ..clearAll()
          ..inputDigit('1')
          ..inputOperator('÷')
          ..inputDigit('3')
          ..evaluate()
          ..memoryAdd()
          ..clearAll()
          ..inputDigit('3')
          ..inputOperator('×')
          ..memoryRecall()
          ..evaluate();
        expect(container.read(calculatorControllerProvider).displayResult, '1');

        // Si el usuario borra parte del prefijo anclado, se suelta el ancla y se evalúa literal.
        ctrl
          ..clearAll()
          ..inputDigit('1')
          ..inputOperator('÷')
          ..inputDigit('3')
          ..evaluate()
          ..inputOperator('×')
          ..deleteLast() // borra '×' -> queda '0.333333333333333'
          ..deleteLast() // borra último '3' -> ancla liberada
          ..inputOperator('×')
          ..inputDigit('3')
          ..evaluate();
        expect(
          container.read(calculatorControllerProvider).displayResult,
          '0.99999999999999',
        );
      },
    );

    test(
      'cuadrado, potencias y factorial de resultados negativos envuelven la base automáticamente',
      () {
        final container = createContainer();
        addTearDown(container.dispose);

        final ctrl = container.read(calculatorControllerProvider.notifier);

        // 3 − 8 = -5 -> x² -> (-5)^2 = 25
        ctrl
          ..inputDigit('3')
          ..inputOperator('−')
          ..inputDigit('8')
          ..evaluate();
        expect(
          container.read(calculatorControllerProvider).displayResult,
          '-5',
        );
        ctrl.inputSquare();
        expect(
          container.read(calculatorControllerProvider).expression,
          '(-5)^2',
        );
        expect(container.read(calculatorControllerProvider).livePreview, '25');
        ctrl.evaluate();
        expect(
          container.read(calculatorControllerProvider).displayResult,
          '25',
        );

        // Negativo periódico encadenado: −1 ÷ 3 = -> x² -> × 9 = 1
        ctrl
          ..clearAll()
          ..inputOperator('−')
          ..inputDigit('1')
          ..inputOperator('÷')
          ..inputDigit('3')
          ..evaluate()
          ..inputSquare()
          ..evaluate()
          ..inputOperator('×')
          ..inputDigit('9')
          ..evaluate();
        expect(container.read(calculatorControllerProvider).displayResult, '1');

        // 3 − 8 = -5 -> x^y 2 = 25 y x^y 0.5 -> domainError
        ctrl
          ..inputDigit('3')
          ..inputOperator('−')
          ..inputDigit('8')
          ..evaluate()
          ..inputOperator('^')
          ..inputDigit('2')
          ..evaluate();
        expect(
          container.read(calculatorControllerProvider).displayResult,
          '25',
        );

        ctrl
          ..inputDigit('3')
          ..inputOperator('−')
          ..inputDigit('8')
          ..evaluate()
          ..inputOperator('^')
          ..inputDigit('0')
          ..inputDecimal()
          ..inputDigit('5')
          ..evaluate();
        expect(
          container.read(calculatorControllerProvider).errorType,
          MathErrorType.domainError,
        );

        // 3 − 8 = -5 -> ! -> (-5)! -> domainError (no -(5!) = -120)
        ctrl
          ..clearAll()
          ..inputDigit('3')
          ..inputOperator('−')
          ..inputDigit('8')
          ..evaluate()
          ..inputPostfix('!')
          ..evaluate();
        expect(
          container.read(calculatorControllerProvider).errorType,
          MathErrorType.domainError,
        );

        // Literal negativo único escrito a mano: −5 -> x² -> (−5)^2 = 25
        ctrl
          ..clearAll()
          ..inputOperator('−')
          ..inputDigit('5')
          ..inputSquare();
        expect(
          container.read(calculatorControllerProvider).expression,
          '(−5)^2',
        );
        ctrl.evaluate();
        expect(
          container.read(calculatorControllerProvider).displayResult,
          '25',
        );

        // Expresión compuesta mantiene precedencia algebraica: 10 − 5 -> x² -> 10−5^2 = -15
        ctrl
          ..clearAll()
          ..inputDigit('1')
          ..inputDigit('0')
          ..inputOperator('−')
          ..inputDigit('5')
          ..inputSquare();
        expect(
          container.read(calculatorControllerProvider).expression,
          '10−5^2',
        );
        ctrl.evaluate();
        expect(
          container.read(calculatorControllerProvider).displayResult,
          '-15',
        );
      },
    );
  });
}
