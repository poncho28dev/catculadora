import 'package:catculador/app/app.dart';
import 'package:catculador/core/platform/platform.dart';
import 'package:catculador/features/onboarding/onboarding.dart';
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
  group('CalculatorFeatureTourOverlay (recorrido guiado de funciones)', () {
    testWidgets(
      'muestra los 5 pasos principales la primera vez, permite retroceder y persiste al terminar',
      (tester) async {
        addTearDown(tester.view.reset);
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(390, 844);

        final repo = InMemorySettingsRepository(
          initial: const AppSettings(
            languagePreference: AppLanguagePreference.es,
            onboardingCompleted: true,
          ),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              settingsRepositoryProvider.overrideWithValue(repo),
              hapticServiceProvider.overrideWithValue(_NoopHapticService()),
              soundServiceProvider.overrideWithValue(_NoopSoundService()),
            ],
            child: const CatculadorApp(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(CalculatorFeatureTourOverlay), findsOneWidget);
        expect(find.text('Tu gato interactivo'), findsOneWidget);
        expect(find.text('Guía rápida • 1 de 5'), findsOneWidget);

        // Paso 2: Modo Básico y Científico
        await tester.tap(find.byKey(const ValueKey('tour_next_button')));
        await tester.pumpAndSettle();
        expect(find.text('Modo Básico y Científico'), findsOneWidget);

        // Retroceder al paso 1 y volver al paso 2
        await tester.tap(find.byKey(const ValueKey('tour_back_button')));
        await tester.pumpAndSettle();
        expect(find.text('Tu gato interactivo'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('tour_next_button')));
        await tester.pumpAndSettle();
        expect(find.text('Modo Básico y Científico'), findsOneWidget);

        // Paso 3: Pantalla de resultado
        await tester.tap(find.byKey(const ValueKey('tour_next_button')));
        await tester.pumpAndSettle();
        expect(find.text('Resultado en vivo y copia rápida'), findsOneWidget);

        // Paso 4: Barra de memoria
        await tester.tap(find.byKey(const ValueKey('tour_next_button')));
        await tester.pumpAndSettle();
        expect(find.text('Barra de memoria'), findsOneWidget);

        // Paso 5: Historial y Ajustes
        await tester.tap(find.byKey(const ValueKey('tour_next_button')));
        await tester.pumpAndSettle();
        expect(find.text('Historial y Ajustes'), findsOneWidget);
        expect(find.text('¡Entendido!'), findsOneWidget);

        // Completar recorrido
        await tester.tap(find.byKey(const ValueKey('tour_finish_button')));
        await tester.pumpAndSettle();

        expect(find.byType(CalculatorFeatureTourOverlay), findsNothing);
        expect(repo.load().featureTourCompleted, isTrue);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'el flujo completo de primer uso encadena Onboarding -> Recorrido de funciones',
      (tester) async {
        addTearDown(tester.view.reset);
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(390, 844);

        final repo = InMemorySettingsRepository(
          initial: const AppSettings(
            languagePreference: AppLanguagePreference.es,
          ),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              settingsRepositoryProvider.overrideWithValue(repo),
              hapticServiceProvider.overrideWithValue(_NoopHapticService()),
              soundServiceProvider.overrideWithValue(_NoopSoundService()),
            ],
            child: const CatculadorApp(),
          ),
        );
        await tester.pumpAndSettle();

        // Primero aparece el onboarding de bienvenida
        expect(find.byType(OnboardingScreen), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('onboarding_skip_button')));
        await tester.pumpAndSettle();

        // Inmediatamente después aparece el recorrido guiado sobre la calculadora
        expect(find.byType(CalculatorFeatureTourOverlay), findsOneWidget);
        expect(find.text('Tu gato interactivo'), findsOneWidget);

        // Omitir el recorrido persiste ambos estados
        await tester.tap(find.byKey(const ValueKey('tour_skip_button')));
        await tester.pumpAndSettle();

        expect(find.byType(CalculatorFeatureTourOverlay), findsNothing);
        expect(repo.load().onboardingCompleted, isTrue);
        expect(repo.load().featureTourCompleted, isTrue);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('en Modo Profesional omite automáticamente el paso del gato', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(390, 844);

      final repo = InMemorySettingsRepository(
        initial: const AppSettings(
          languagePreference: AppLanguagePreference.es,
          onboardingCompleted: true,
          professionalMode: true,
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            settingsRepositoryProvider.overrideWithValue(repo),
            hapticServiceProvider.overrideWithValue(_NoopHapticService()),
            soundServiceProvider.overrideWithValue(_NoopSoundService()),
          ],
          child: const CatculadorApp(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Guía rápida • 1 de 4'), findsOneWidget);
      expect(find.text('Modo Básico y Científico'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('permite relanzar el recorrido de funciones desde Ajustes', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(360, 640);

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

      expect(find.byType(CalculatorFeatureTourOverlay), findsNothing);

      await tester.tap(find.byKey(const ValueKey('open_settings_button')));
      await tester.pumpAndSettle();

      final replayTourTile = find.byKey(const ValueKey('settings_replay_tour'));
      await tester.scrollUntilVisible(
        replayTourTile,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(replayTourTile);
      await tester.pumpAndSettle();
      await tester.tap(replayTourTile);
      await tester.pumpAndSettle();

      expect(find.byType(CalculatorFeatureTourOverlay), findsOneWidget);
      expect(find.text('Tu gato interactivo'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('CalculatorFeatureTourOverlay Matriz Responsive (0 overflows)', () {
    final viewports = <({String name, Size size, double textScale})>[
      (
        name: 'Compact vertical 360x640',
        size: const Size(360, 640),
        textScale: 1.0,
      ),
      (
        name: 'Compact vertical 360x640 con TextScaler 1.5x',
        size: const Size(360, 640),
        textScale: 1.5,
      ),
      (
        name: 'Teléfono horizontal 800x360',
        size: const Size(800, 360),
        textScale: 1.0,
      ),
      (
        name: 'Tablet horizontal 1280x800',
        size: const Size(1280, 800),
        textScale: 1.0,
      ),
    ];

    for (final vp in viewports) {
      testWidgets('sin overflow en todos los pasos (${vp.name})', (
        tester,
      ) async {
        addTearDown(tester.view.reset);
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = vp.size;

        final repo = InMemorySettingsRepository(
          initial: const AppSettings(
            languagePreference: AppLanguagePreference.es,
            onboardingCompleted: true,
          ),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              settingsRepositoryProvider.overrideWithValue(repo),
              hapticServiceProvider.overrideWithValue(_NoopHapticService()),
              soundServiceProvider.overrideWithValue(_NoopSoundService()),
            ],
            child: MediaQuery(
              data: MediaQueryData(
                size: vp.size,
                textScaler: TextScaler.linear(vp.textScale),
              ),
              child: const CatculadorApp(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(CalculatorFeatureTourOverlay), findsOneWidget);
        expect(tester.takeException(), isNull);

        for (var step = 0; step < 5; step++) {
          final nextFinder = find.byKey(const ValueKey('tour_next_button'));
          if (nextFinder.evaluate().isEmpty) {
            break;
          }
          await tester.tap(nextFinder);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull);
        }

        expect(
          find.byKey(const ValueKey('tour_finish_button')),
          findsOneWidget,
        );
        await tester.tap(find.byKey(const ValueKey('tour_finish_button')));
        await tester.pumpAndSettle();
        expect(find.byType(CalculatorFeatureTourOverlay), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
