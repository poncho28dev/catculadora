import 'package:catculador/app/app.dart';
import 'package:catculador/core/platform/platform.dart';
import 'package:catculador/core/theme/app_theme_preference.dart';
import 'package:catculador/features/history/data/history_repository_impl.dart';
import 'package:catculador/features/history/presentation/providers/history_providers.dart';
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

final class _NoopScreenAwakeService implements ScreenAwakeService {
  @override
  Future<void> setKeepScreenOn({required bool enabled}) async {}
}

final class _NoopScreenOrientationService implements ScreenOrientationService {
  @override
  Future<void> setAllowRotation({required bool allowed}) async {}
}

void main() {
  group('Directrices WCAG / Accesibilidad (meetsGuideline)', () {
    Future<void> pumpApp(
      WidgetTester tester, {
      required AppSettings settings,
      Size size = const Size(412, 915),
      double textScale = 1.0,
      InMemoryHistoryRepository? historyRepo,
    }) async {
      addTearDown(tester.view.reset);
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = size;

      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            hapticServiceProvider.overrideWithValue(_NoopHapticService()),
            soundServiceProvider.overrideWithValue(_NoopSoundService()),
            screenAwakeServiceProvider.overrideWithValue(
              _NoopScreenAwakeService(),
            ),
            screenOrientationServiceProvider.overrideWithValue(
              _NoopScreenOrientationService(),
            ),
            settingsRepositoryProvider.overrideWithValue(
              InMemorySettingsRepository(initial: settings),
            ),
            if (historyRepo != null)
              historyRepositoryProvider.overrideWithValue(historyRepo),
          ],
          child: MediaQuery(
            data: MediaQueryData(
              size: size,
              textScaler: TextScaler.linear(textScale),
            ),
            child: const CatculadorApp(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets(
      'Calculadora (Claro y Oscuro) cumple androidTapTarget, labeledTapTarget y textContrast',
      (tester) async {
        for (final themePref in <AppThemePreference>[
          AppThemePreference.light,
          AppThemePreference.dark,
        ]) {
          final handle = tester.ensureSemantics();
          await pumpApp(
            tester,
            settings: AppSettings(
              themePreference: themePref,
              languagePreference: AppLanguagePreference.es,
              onboardingCompleted: true,
              featureTourCompleted: true,
            ),
          );

          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));

          // Activar modo científico y verificar de nuevo objetivos táctiles y contraste.
          await tester.tap(find.text('Básica'));
          await tester.pumpAndSettle();
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));

          handle.dispose();
        }
      },
    );

    testWidgets(
      'Historial, Ajustes, Sonido y Catculadora Pro cumplen directrices de accesibilidad',
      (tester) async {
        final historyRepo = InMemoryHistoryRepository();
        await historyRepo.saveEntry(
          expression: '125+75',
          result: '200',
          angleUnitCode: 'deg',
        );

        final handle = tester.ensureSemantics();
        await pumpApp(
          tester,
          historyRepo: historyRepo,
          settings: const AppSettings(
            themePreference: AppThemePreference.light,
            languagePreference: AppLanguagePreference.es,
            onboardingCompleted: true,
            featureTourCompleted: true,
          ),
        );

        // Historial
        await tester.tap(find.byKey(const ValueKey('open_history_button')));
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();

        // Ajustes
        await tester.tap(find.byKey(const ValueKey('open_settings_button')));
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));

        // Catculadora Pro
        await tester.tap(find.byKey(const ValueKey('settings_nav_pro')));
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();

        // Sonido y Vibración
        await tester.tap(find.byKey(const ValueKey('settings_nav_audio')));
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();

        // Mascota y Color
        await tester.tap(find.byKey(const ValueKey('settings_nav_cat')));
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();

        // Cálculo y Formato
        final calcNav = find.byKey(const ValueKey('settings_nav_calculation'));
        await tester.scrollUntilVisible(
          calcNav,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.tap(calcNav);
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));

        handle.dispose();
      },
    );

    testWidgets(
      'Calculadora y Ajustes renderizan sin overflow con TextScaler 2.0x en 360x640',
      (tester) async {
        await pumpApp(
          tester,
          size: const Size(360, 640),
          textScale: 2.0,
          settings: const AppSettings(
            themePreference: AppThemePreference.light,
            languagePreference: AppLanguagePreference.es,
            onboardingCompleted: true,
            featureTourCompleted: true,
          ),
        );
        expect(tester.takeException(), isNull);

        await tester.tap(find.byKey(const ValueKey('open_settings_button')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        final calcNav = find.byKey(const ValueKey('settings_nav_calculation'));
        await tester.scrollUntilVisible(
          calcNav,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(calcNav);
        await tester.pumpAndSettle();
        await tester.tap(calcNav);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  });
}
