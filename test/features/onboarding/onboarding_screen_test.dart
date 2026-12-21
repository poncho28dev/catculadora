import 'package:catculador/app/app.dart';
import 'package:catculador/core/platform/platform.dart';
import 'package:catculador/core/theme/theme.dart';
import 'package:catculador/features/cat_companion/domain/entities/cat_mood.dart';
import 'package:catculador/features/cat_companion/presentation/providers/cat_companion_providers.dart';
import 'package:catculador/features/cat_companion/presentation/widgets/cat_avatar_widget.dart';
import 'package:catculador/features/onboarding/onboarding.dart';
import 'package:catculador/features/settings/data/settings_repository_impl.dart';
import 'package:catculador/features/settings/domain/entities/app_language_preference.dart';
import 'package:catculador/features/settings/domain/entities/app_settings.dart';
import 'package:catculador/features/settings/presentation/providers/settings_providers.dart';
import 'package:catculador/features/settings/presentation/screens/settings_screen.dart';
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
  group('OnboardingScreen (flujo inicial, personalización y replay)', () {
    testWidgets(
      'muestra el onboarding en primer arranque, permite acariciar, personalizar en vivo y entrar a la calculadora',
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

        expect(find.byType(OnboardingScreen), findsOneWidget);
        expect(find.text('¡Bienvenido a Catculadora!'), findsOneWidget);

        final container = ProviderScope.containerOf(
          tester.element(find.byType(OnboardingScreen)),
        );

        // Acariciar al gato en el paso 1
        await tester.tap(find.byType(CatAvatarWidget));
        await tester.pump(const Duration(milliseconds: 100));
        expect(container.read(catCompanionControllerProvider), CatMood.playful);

        // Avanzar al paso 2
        await tester.tap(find.byKey(const ValueKey('onboarding_next_button')));
        await tester.pumpAndSettle();
        expect(find.text('Precisión y orden en cada cálculo'), findsOneWidget);

        // Retroceder al paso 1 y avanzar hasta el paso 3
        await tester.tap(find.byKey(const ValueKey('onboarding_back_button')));
        await tester.pumpAndSettle();
        expect(find.text('¡Bienvenido a Catculadora!'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('onboarding_next_button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('onboarding_next_button')));
        await tester.pumpAndSettle();
        expect(find.text('Hazla tuya'), findsOneWidget);

        // Personalizar opciones 100 % gratuitas (sin candados Pro): tema, sonido de teclas y gato
        expect(find.byIcon(Icons.lock_outline_rounded), findsNothing);
        await tester.tap(find.text('Oscuro'));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('onboarding_sound_switch')));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('onboarding_cat_sound_switch')),
        );
        await tester.pumpAndSettle();

        // Finalizar onboarding
        await tester.tap(
          find.byKey(const ValueKey('onboarding_finish_button')),
        );
        await tester.pumpAndSettle();

        expect(find.byType(OnboardingScreen), findsNothing);
        expect(find.text('Básica'), findsOneWidget);

        final saved = repo.load();
        expect(saved.onboardingCompleted, isTrue);
        expect(saved.themePreference, AppThemePreference.dark);
        expect(saved.soundEnabled, isTrue);
        expect(saved.catSoundEnabled, isTrue);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('botón Omitir salta directamente a la calculadora y persiste', (
      tester,
    ) async {
      addTearDown(tester.view.reset);
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(360, 640);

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

      await tester.tap(find.byKey(const ValueKey('onboarding_skip_button')));
      await tester.pumpAndSettle();

      expect(find.byType(OnboardingScreen), findsNothing);
      expect(find.text('Básica'), findsOneWidget);
      expect(repo.load().onboardingCompleted, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('permite reabrir la guía de bienvenida desde Ajustes', (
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

      await tester.tap(find.byKey(const ValueKey('open_settings_button')));
      await tester.pumpAndSettle();

      final replayTile = find.byKey(
        const ValueKey('settings_replay_onboarding'),
      );
      await tester.scrollUntilVisible(
        replayTile,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(replayTile);
      await tester.pumpAndSettle();
      await tester.tap(replayTile);
      await tester.pumpAndSettle();

      expect(find.byType(OnboardingScreen), findsOneWidget);
      expect(find.text('Cerrar'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('onboarding_skip_button')));
      await tester.pumpAndSettle();

      expect(find.byType(SettingsScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('OnboardingScreen Matriz Responsive (0 overflows en los 3 pasos)', () {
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
      testWidgets('sin overflow en ${vp.name}', (tester) async {
        addTearDown(tester.view.reset);
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = vp.size;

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
        expect(tester.takeException(), isNull);

        // Paso 2
        await tester.tap(find.byKey(const ValueKey('onboarding_next_button')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Paso 3
        await tester.tap(find.byKey(const ValueKey('onboarding_next_button')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      });
    }
  });
}
