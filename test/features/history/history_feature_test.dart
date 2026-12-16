import 'package:catculador/app/app.dart';
import 'package:catculador/core/math_engine/models/angle_unit.dart';
import 'package:catculador/core/platform/platform.dart';
import 'package:catculador/features/calculator/presentation/providers/calculator_controller.dart';
import 'package:catculador/features/history/presentation/providers/history_providers.dart';
import 'package:catculador/features/history/presentation/screens/history_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

final class _NoopHapticService implements HapticService {
  @override
  Future<void> trigger(CatHapticType type, {required bool enabled}) async {}
}

final class _NoopSoundService implements SoundService {
  @override
  Future<void> play(CatSoundEffect effect, {required bool enabled}) async {}

  @override
  Future<void> dispose() async {}
}

void main() {
  group('HistoryController (persistencia, búsqueda y limpieza)', () {
    test(
      'guarda, filtra por búsqueda, elimina individualmente y vacía todo',
      () async {
        final container = ProviderContainer();
        addTearDown(container.dispose);

        // Carga inicial vacía.
        expect(await container.read(historyControllerProvider.future), isEmpty);

        final ctrl = container.read(historyControllerProvider.notifier);
        await ctrl.addEntry(
          expression: '12+8',
          result: '20',
          angleUnit: AngleUnit.degrees,
        );
        await ctrl.addEntry(
          expression: 'sin(30)',
          result: '0.5',
          angleUnit: AngleUnit.degrees,
        );

        final all = await container.read(historyControllerProvider.future);
        expect(all.length, 2);
        expect(all.first.expression, 'sin(30)');

        // Filtrado por expresión.
        container.read(historySearchQueryProvider.notifier).setQuery('sin');
        final filtered = await container.read(historyControllerProvider.future);
        expect(filtered.length, 1);
        expect(filtered.first.result, '0.5');

        // Limpiar filtro y eliminar una entrada.
        container.read(historySearchQueryProvider.notifier).clear();
        final restored = await container.read(historyControllerProvider.future);
        await ctrl.deleteEntry(restored.first.id);
        expect(
          (await container.read(historyControllerProvider.future)).length,
          1,
        );

        // Vaciar todo.
        await ctrl.clearAll();
        expect(await container.read(historyControllerProvider.future), isEmpty);
      },
    );
  });

  group('HistoryScreen (integración con calculadora)', () {
    testWidgets('muestra cálculo guardado, filtra y reutiliza resultado', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(412, 915);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            hapticServiceProvider.overrideWithValue(_NoopHapticService()),
            soundServiceProvider.overrideWithValue(_NoopSoundService()),
          ],
          child: const CatculadorApp(),
        ),
      );
      await tester.pumpAndSettle();

      // Evaluar 9 × 6 = 54 en la calculadora.
      await tester.tap(find.text('9'));
      await tester.pump();
      await tester.tap(find.text('×'));
      await tester.pump();
      await tester.tap(find.text('6'));
      await tester.pump();
      await tester.tap(find.text('='));
      await tester.pumpAndSettle();

      // Abrir pantalla de historial.
      await tester.tap(find.byKey(const ValueKey('open_history_button')));
      await tester.pumpAndSettle();

      expect(find.byType(HistoryScreen), findsOneWidget);
      expect(find.text('9×6'), findsOneWidget);
      expect(find.text('= 54'), findsOneWidget);

      // Buscar resultado.
      await tester.enterText(
        find.byKey(const ValueKey('history_search_field')),
        '54',
      );
      await tester.pumpAndSettle();
      expect(find.text('= 54'), findsOneWidget);

      // Tocar entrada reutiliza el resultado y regresa a la calculadora.
      final container = ProviderScope.containerOf(
        tester.element(find.byType(HistoryScreen)),
      );
      await tester.tap(find.text('= 54'));
      await tester.pumpAndSettle();

      expect(container.read(calculatorControllerProvider).expression, '54');
      expect(tester.takeException(), isNull);
    });
  });
}
