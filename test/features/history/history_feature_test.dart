import 'package:catculador/app/app.dart';
import 'package:catculador/core/math_engine/models/angle_unit.dart';
import 'package:catculador/core/platform/platform.dart';
import 'package:catculador/features/calculator/presentation/providers/calculator_controller.dart';
import 'package:catculador/features/history/presentation/providers/history_providers.dart';
import 'package:catculador/features/history/presentation/screens/history_screen.dart';
import 'package:catculador/features/settings/data/settings_repository_impl.dart';
import 'package:catculador/features/settings/domain/entities/app_language_preference.dart';
import 'package:catculador/features/settings/domain/entities/app_settings.dart';
import 'package:catculador/features/settings/presentation/providers/settings_providers.dart';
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

    testWidgets(
      'permite añadir notas gratis desde la calculadora y editarlas, buscarlas y quitarlas en el historial',
      (tester) async {
        addTearDown(tester.view.reset);
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(360, 640);

        // Usuario gratuito (isPro: false) para confirmar que Notas es 100 % gratis.
        final settingsRepo = InMemorySettingsRepository(
          initial: const AppSettings(
            languagePreference: AppLanguagePreference.es,
            onboardingCompleted: true,
            featureTourCompleted: true,
          ),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              settingsRepositoryProvider.overrideWithValue(settingsRepo),
              hapticServiceProvider.overrideWithValue(_NoopHapticService()),
              soundServiceProvider.overrideWithValue(_NoopSoundService()),
            ],
            child: const CatculadorApp(),
          ),
        );
        await tester.pumpAndSettle();

        // Antes de evaluar no aparece el botón de nota en el display.
        expect(find.byKey(const ValueKey('display_note_button')), findsNothing);

        // Evaluar 12 + 8 = 20.
        await tester.tap(find.text('1'));
        await tester.pump();
        await tester.tap(find.text('2'));
        await tester.pump();
        await tester.tap(find.text('+'));
        await tester.pump();
        await tester.tap(find.text('8'));
        await tester.pump();
        await tester.tap(find.text('='));
        await tester.pumpAndSettle();

        // Aparece el botón de añadir nota en la calculadora.
        final displayNoteBtn = find.byKey(
          const ValueKey('display_note_button'),
        );
        expect(displayNoteBtn, findsOneWidget);
        await tester.tap(displayNoteBtn);
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const ValueKey('history_note_text_field')),
          'Renta marzo',
        );
        await tester.tap(
          find.byKey(const ValueKey('history_note_save_button')),
        );
        await tester.pumpAndSettle();

        // La nota se muestra inmediatamente en el display.
        expect(
          find.byKey(const ValueKey('display_result_note')),
          findsOneWidget,
        );
        expect(find.text('Renta marzo'), findsOneWidget);

        // Abrir historial y verificar que aparece la nota y se puede buscar por ella.
        await tester.tap(find.byKey(const ValueKey('open_history_button')));
        await tester.pumpAndSettle();
        expect(find.text('Renta marzo'), findsOneWidget);

        await tester.enterText(
          find.byKey(const ValueKey('history_search_field')),
          'renta',
        );
        await tester.pumpAndSettle();
        expect(find.text('12+8'), findsOneWidget);
        expect(find.text('Renta marzo'), findsOneWidget);

        // Editar nota desde el Historial.
        final container = ProviderScope.containerOf(
          tester.element(find.byType(HistoryScreen)),
        );
        final entryId = container
            .read(historyControllerProvider)
            .requireValue
            .single
            .id;
        await tester.tap(find.byKey(ValueKey('history_note_button_$entryId')));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const ValueKey('history_note_text_field')),
          'Pago renta final',
        );
        await tester.tap(
          find.byKey(const ValueKey('history_note_save_button')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Pago renta final'), findsOneWidget);
        expect(
          container.read(calculatorControllerProvider).lastResultNote,
          'Pago renta final',
        );

        // Quitar nota desde el Historial.
        await tester.tap(find.byKey(ValueKey('history_note_button_$entryId')));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('history_note_remove_button')),
        );
        await tester.pumpAndSettle();
        expect(
          container.read(calculatorControllerProvider).lastResultNote,
          isNull,
        );
        expect(tester.takeException(), isNull);
      },
    );
  });
}
