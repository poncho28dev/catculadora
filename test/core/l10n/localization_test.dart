import 'package:catculador/app/app.dart';
import 'package:catculador/core/platform/platform.dart';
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
  group('Internacionalización (ES, EN, PT, FR, JA) y selector manual', () {
    testWidgets(
      'permite cambiar entre los 5 idiomas desde Apariencia y Pantalla y traduce la app en vivo',
      (tester) async {
        addTearDown(tester.view.reset);
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(360, 640);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              hapticServiceProvider.overrideWithValue(_NoopHapticService()),
              soundServiceProvider.overrideWithValue(_NoopSoundService()),
              screenAwakeServiceProvider.overrideWithValue(
                _NoopScreenAwakeService(),
              ),
              screenOrientationServiceProvider.overrideWithValue(
                _NoopScreenOrientationService(),
              ),
            ],
            child: const CatculadorApp(),
          ),
        );
        await tester.pumpAndSettle();

        // Entrar a Ajustes -> Apariencia y Pantalla
        await tester.tap(find.byKey(const ValueKey('open_settings_button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('settings_nav_appearance')));
        await tester.pumpAndSettle();

        final cases =
            <({AppLanguagePreference lang, String screenTitle, String theme})>[
              (
                lang: AppLanguagePreference.en,
                screenTitle: 'Appearance & Display',
                theme: 'App theme',
              ),
              (
                lang: AppLanguagePreference.pt,
                screenTitle: 'Aparência e Tela',
                theme: 'Tema do aplicativo',
              ),
              (
                lang: AppLanguagePreference.fr,
                screenTitle: 'Apparence et Écran',
                theme: "Thème de l'application",
              ),
              (
                lang: AppLanguagePreference.ja,
                screenTitle: '外観と画面',
                theme: 'アプリテーマ',
              ),
              (
                lang: AppLanguagePreference.es,
                screenTitle: 'Apariencia y Pantalla',
                theme: 'Tema de la aplicación',
              ),
            ];

        for (final item in cases) {
          final chip = find.byKey(
            ValueKey('language_option_${item.lang.name}'),
          );
          await tester.ensureVisible(chip);
          await tester.pumpAndSettle();
          await tester.tap(chip);
          await tester.pumpAndSettle();

          expect(find.text(item.screenTitle), findsOneWidget);
          await tester.scrollUntilVisible(
            find.text(item.theme),
            -150,
            scrollable: find.byType(Scrollable).last,
          );
          expect(find.text(item.theme), findsOneWidget);
        }

        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'en modo Sistema sigue el idioma del dispositivo (ej. japonés y francés)',
      (tester) async {
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(360, 640);
        tester.platformDispatcher.localesTestValue = const <Locale>[
          Locale('ja', 'JP'),
        ];

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              settingsRepositoryProvider.overrideWithValue(
                InMemorySettingsRepository(
                  initial: const AppSettings(
                    onboardingCompleted: true,
                    featureTourCompleted: true,
                  ),
                ),
              ),
              hapticServiceProvider.overrideWithValue(_NoopHapticService()),
              soundServiceProvider.overrideWithValue(_NoopSoundService()),
              screenAwakeServiceProvider.overrideWithValue(
                _NoopScreenAwakeService(),
              ),
              screenOrientationServiceProvider.overrideWithValue(
                _NoopScreenOrientationService(),
              ),
            ],
            child: const CatculadorApp(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('基本'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('open_settings_button')));
        await tester.pumpAndSettle();
        expect(find.text('設定'), findsOneWidget);

        // Cambia el idioma del SO a francés y verifica actualización automática
        tester.platformDispatcher.localesTestValue = const <Locale>[
          Locale('fr', 'FR'),
        ];
        await tester.pumpAndSettle();
        expect(find.text('Paramètres'), findsOneWidget);

        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'sin overflow en Francés y Japonés en 360x640 con TextScaler 1.5x',
      (tester) async {
        addTearDown(tester.view.reset);
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(360, 640);

        for (final lang in const <AppLanguagePreference>[
          AppLanguagePreference.fr,
          AppLanguagePreference.ja,
        ]) {
          await tester.pumpWidget(
            ProviderScope(
              key: ValueKey('scope_${lang.name}'),
              overrides: [
                settingsRepositoryProvider.overrideWithValue(
                  InMemorySettingsRepository(
                    initial: AppSettings(
                      languagePreference: lang,
                      onboardingCompleted: true,
                      featureTourCompleted: true,
                    ),
                  ),
                ),
                hapticServiceProvider.overrideWithValue(_NoopHapticService()),
                soundServiceProvider.overrideWithValue(_NoopSoundService()),
                screenAwakeServiceProvider.overrideWithValue(
                  _NoopScreenAwakeService(),
                ),
                screenOrientationServiceProvider.overrideWithValue(
                  _NoopScreenOrientationService(),
                ),
              ],
              child: const MediaQuery(
                data: MediaQueryData(
                  size: Size(360, 640),
                  textScaler: TextScaler.linear(1.5),
                ),
                child: CatculadorApp(),
              ),
            ),
          );
          await tester.pumpAndSettle();

          await tester.tap(find.byKey(const ValueKey('open_settings_button')));
          await tester.pumpAndSettle();
          await tester.tap(
            find.byKey(const ValueKey('settings_nav_appearance')),
          );
          await tester.pumpAndSettle();

          expect(
            tester.takeException(),
            isNull,
            reason: 'Overflow detectado en idioma ${lang.name}',
          );
        }
      },
    );
  });
}
