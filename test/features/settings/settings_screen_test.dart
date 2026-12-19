import 'package:catculador/app/app.dart';
import 'package:catculador/core/platform/platform.dart';
import 'package:catculador/core/theme/app_theme.dart';
import 'package:catculador/core/theme/cat_appearance.dart';
import 'package:catculador/features/cat_companion/domain/entities/cat_mood.dart';
import 'package:catculador/features/cat_companion/presentation/widgets/cat_avatar_widget.dart';
import 'package:catculador/features/settings/domain/entities/number_grouping_style.dart';
import 'package:catculador/features/settings/presentation/providers/settings_providers.dart';
import 'package:catculador/features/settings/presentation/screens/appearance_settings_screen.dart';
import 'package:catculador/features/settings/presentation/screens/audio_haptics_settings_screen.dart';
import 'package:catculador/features/settings/presentation/screens/calculation_settings_screen.dart';
import 'package:catculador/features/settings/presentation/screens/cat_companion_settings_screen.dart';
import 'package:catculador/features/settings/presentation/screens/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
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

final class _FakeScreenAwakeService implements ScreenAwakeService {
  final List<bool> calls = <bool>[];

  @override
  Future<void> setKeepScreenOn({required bool enabled}) async {
    calls.add(enabled);
  }
}

final class _FakeScreenOrientationService implements ScreenOrientationService {
  final List<bool> calls = <bool>[];

  @override
  Future<void> setAllowRotation({required bool allowed}) async {
    calls.add(allowed);
  }
}

final class _FakeExternalLinkService implements ExternalLinkService {
  final List<String> openedUrls = <String>[];

  @override
  Future<bool> openUrl(String url) async {
    openedUrls.add(url);
    return true;
  }
}

void main() {
  group('SettingsScreen por subpantallas y Política de privacidad', () {
    testWidgets(
      'navega a cada subpantalla (Mascota, Apariencia, Sonido, Cálculo y Privacidad) en 360x640 sin overflow',
      (tester) async {
        addTearDown(tester.view.reset);
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(360, 640);
        final fakeScreenAwake = _FakeScreenAwakeService();
        final fakeScreenOrientation = _FakeScreenOrientationService();
        final fakeExternalLink = _FakeExternalLinkService();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              hapticServiceProvider.overrideWithValue(_NoopHapticService()),
              soundServiceProvider.overrideWithValue(_NoopSoundService()),
              screenAwakeServiceProvider.overrideWithValue(fakeScreenAwake),
              screenOrientationServiceProvider.overrideWithValue(
                fakeScreenOrientation,
              ),
              externalLinkServiceProvider.overrideWithValue(fakeExternalLink),
            ],
            child: const CatculadorApp(),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const ValueKey('open_settings_button')));
        await tester.pumpAndSettle();

        final container = ProviderScope.containerOf(
          tester.element(find.byType(SettingsScreen)),
        );

        expect(find.byType(SettingsScreen), findsOneWidget);

        // 1. Subpantalla Mascota y Color
        await tester.tap(find.byKey(const ValueKey('settings_nav_cat')));
        await tester.pumpAndSettle();
        expect(find.byType(CatCompanionSettingsScreen), findsOneWidget);
        expect(find.byType(CatAvatarWidget), findsOneWidget);
        expect(find.textContaining('independiente del tema'), findsNothing);

        await tester.tap(find.byKey(const ValueKey('cat_color_siameseCat')));
        await tester.pumpAndSettle();
        expect(
          container.read(settingsControllerProvider).catAppearance,
          CatAppearance.siameseCat,
        );

        final proSwitch = find.byKey(
          const ValueKey('settings_professional_mode_switch'),
        );
        await tester.scrollUntilVisible(
          proSwitch,
          200,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.ensureVisible(proSwitch);
        await tester.pumpAndSettle();
        await tester.tap(proSwitch);
        await tester.pumpAndSettle();
        expect(find.byType(CatAvatarWidget), findsNothing);
        expect(
          find.byKey(const ValueKey('cat_moods_guide_card')),
          findsNothing,
        );
        // Volver a desactivar Modo Profesional para continuar
        await tester.ensureVisible(proSwitch);
        await tester.pumpAndSettle();
        await tester.tap(proSwitch);
        await tester.pumpAndSettle();
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();

        // 2. Subpantalla Apariencia y Pantalla
        await tester.tap(find.byKey(const ValueKey('settings_nav_appearance')));
        await tester.pumpAndSettle();
        expect(find.byType(AppearanceSettingsScreen), findsOneWidget);
        expect(find.text('Tema de la aplicación'), findsOneWidget);

        await tester.tap(find.text('Oscuro'));
        await tester.pumpAndSettle();
        expect(
          container.read(settingsControllerProvider).catAppearance,
          CatAppearance.siameseCat,
        );

        final keepScreenOnSwitch = find.byKey(
          const ValueKey('settings_keep_screen_on_switch'),
        );
        await tester.scrollUntilVisible(
          keepScreenOnSwitch,
          200,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.ensureVisible(keepScreenOnSwitch);
        await tester.pumpAndSettle();
        await tester.tap(keepScreenOnSwitch);
        await tester.pumpAndSettle();
        expect(container.read(settingsControllerProvider).keepScreenOn, isTrue);
        expect(fakeScreenAwake.calls.last, isTrue);

        expect(
          container.read(settingsControllerProvider).allowRotation,
          isTrue,
        );
        expect(fakeScreenOrientation.calls.first, isTrue);
        final rotationSwitch = find.byKey(
          const ValueKey('settings_allow_rotation_switch'),
        );
        await tester.scrollUntilVisible(
          rotationSwitch,
          200,
          scrollable: find.byType(Scrollable).last,
        );
        await tester.ensureVisible(rotationSwitch);
        await tester.pumpAndSettle();
        await tester.tap(rotationSwitch);
        await tester.pumpAndSettle();
        expect(
          container.read(settingsControllerProvider).allowRotation,
          isFalse,
        );
        expect(fakeScreenOrientation.calls.last, isFalse);

        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(find.textContaining('Solo vertical'), findsOneWidget);

        // 3. Subpantalla Sonido y Vibración
        await tester.tap(find.byKey(const ValueKey('settings_nav_audio')));
        await tester.pumpAndSettle();
        expect(find.byType(AudioHapticsSettingsScreen), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('settings_sound_switch')));
        await tester.pumpAndSettle();
        expect(container.read(settingsControllerProvider).soundEnabled, isTrue);
        expect(
          container.read(settingsControllerProvider).catSoundEnabled,
          isFalse,
        );

        await tester.tap(
          find.byKey(const ValueKey('settings_cat_sound_switch')),
        );
        await tester.pumpAndSettle();
        expect(
          container.read(settingsControllerProvider).catSoundEnabled,
          isTrue,
        );
        expect(container.read(settingsControllerProvider).soundEnabled, isTrue);

        // Desactivar sonido de teclas mantiene activo el sonido del gato.
        await tester.tap(find.byKey(const ValueKey('settings_sound_switch')));
        await tester.pumpAndSettle();
        expect(
          container.read(settingsControllerProvider).soundEnabled,
          isFalse,
        );
        expect(
          container.read(settingsControllerProvider).catSoundEnabled,
          isTrue,
        );

        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(find.textContaining('Sonidos activos'), findsOneWidget);

        // 4. Subpantalla Cálculo y Formato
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
        expect(find.byType(CalculationSettingsScreen), findsOneWidget);

        final dotCommaChip = find.byKey(
          const ValueKey('grouping_style_dotComma'),
        );
        await tester.ensureVisible(dotCommaChip);
        await tester.pumpAndSettle();
        await tester.tap(dotCommaChip);
        await tester.pumpAndSettle();
        expect(
          container.read(settingsControllerProvider).numberGroupingStyle,
          NumberGroupingStyle.dotComma,
        );
        expect(find.text('1.234.567,89'), findsOneWidget);
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();

        // 5. Enlace directo a Política de privacidad (GitHub Pages)
        final privacyTile = find.byKey(const ValueKey('settings_nav_privacy'));
        await tester.scrollUntilVisible(
          privacyTile,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(privacyTile);
        await tester.pumpAndSettle();
        expect(find.text(SettingsScreen.privacyPolicyUrl), findsNothing);
        await tester.tap(privacyTile);
        await tester.pumpAndSettle();

        expect(fakeExternalLink.openedUrls, <String>[
          SettingsScreen.privacyPolicyUrl,
        ]);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'usa NavigationRail en tablet Expanded (1280x800) navegando entre 3 módulos sin conversor',
      (tester) async {
        addTearDown(tester.view.reset);
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(1280, 800);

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

        final navigationRail = find.byKey(
          const ValueKey('expanded_navigation_rail'),
        );
        expect(navigationRail, findsOneWidget);
        expect(find.text('Conversor'), findsNothing);

        await tester.tap(
          find.descendant(of: navigationRail, matching: find.text('Historial')),
        );
        await tester.pumpAndSettle();
        expect(find.text('Aún no hay cálculos guardados'), findsOneWidget);

        await tester.tap(
          find.descendant(of: navigationRail, matching: find.text('Ajustes')),
        );
        await tester.pumpAndSettle();
        final offlineTile = find.text('Catculadora • Sin anuncios y Offline');
        await tester.scrollUntilVisible(
          offlineTile,
          200,
          scrollable: find.byType(Scrollable).last,
        );
        expect(offlineTile, findsOneWidget);

        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'CatCompanionSettingsScreen muestra los 5 estados con imagen SVG y descripción sin overflow en 360x640 con TextScaler 1.5x',
      (tester) async {
        addTearDown(tester.view.reset);
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(360, 640);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              hapticServiceProvider.overrideWithValue(_NoopHapticService()),
              soundServiceProvider.overrideWithValue(_NoopSoundService()),
            ],
            child: MaterialApp(
              theme: AppTheme.light(useGoogleFonts: false),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(
                  context,
                ).copyWith(textScaler: const TextScaler.linear(1.5)),
                child: child!,
              ),
              home: const CatCompanionSettingsScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final scrollable = find.byType(Scrollable).first;
        for (final mood in CatMood.values) {
          final rowFinder = find.byKey(ValueKey('cat_mood_guide_${mood.name}'));
          await tester.scrollUntilVisible(
            rowFinder,
            180,
            scrollable: scrollable,
          );
          await tester.pumpAndSettle();

          expect(rowFinder, findsOneWidget);
          expect(
            find.descendant(of: rowFinder, matching: find.byType(SvgPicture)),
            findsOneWidget,
          );
          expect(
            find.descendant(
              of: rowFinder,
              matching: find.text(mood.displayName),
            ),
            findsOneWidget,
          );
          expect(
            find.descendant(
              of: rowFinder,
              matching: find.text(mood.shortDescription),
            ),
            findsOneWidget,
          );
          if (mood.isBaseMood) {
            expect(
              find.descendant(of: rowFinder, matching: find.text('Base')),
              findsOneWidget,
            );
          } else {
            expect(
              find.byKey(ValueKey('cat_mood_switch_${mood.name}')),
              findsOneWidget,
            );
          }
        }

        final container = ProviderScope.containerOf(
          tester.element(find.byType(CatCompanionSettingsScreen)),
        );

        // Desactivar un estado individualmente (Dormido).
        final sleepySwitch = find.byKey(
          const ValueKey('cat_mood_switch_sleepy'),
        );
        await tester.scrollUntilVisible(
          sleepySwitch,
          -180,
          scrollable: scrollable,
        );
        await tester.ensureVisible(sleepySwitch);
        await tester.pumpAndSettle();
        await tester.tap(sleepySwitch);
        await tester.pumpAndSettle();
        expect(
          container
              .read(settingsControllerProvider)
              .isCatMoodEnabled(CatMood.sleepy),
          isFalse,
        );
        expect(
          container
              .read(settingsControllerProvider)
              .enabledReactiveCatMoodCount,
          3,
        );

        // Desactivar todos los estados en conjunto y luego reactivarlos.
        final toggleAll = find.byKey(const ValueKey('cat_moods_toggle_all'));
        await tester.scrollUntilVisible(
          toggleAll,
          -200,
          scrollable: scrollable,
        );
        await tester.ensureVisible(toggleAll);
        await tester.pumpAndSettle();
        await tester.tap(toggleAll);
        await tester.pumpAndSettle();
        expect(
          container.read(settingsControllerProvider).anyReactiveCatMoodEnabled,
          isFalse,
        );
        expect(
          container
              .read(settingsControllerProvider)
              .isCatMoodEnabled(CatMood.happy),
          isTrue,
        );

        await tester.tap(toggleAll);
        await tester.pumpAndSettle();
        expect(
          container.read(settingsControllerProvider).allReactiveCatMoodsEnabled,
          isTrue,
        );

        expect(tester.takeException(), isNull);
      },
    );
  });
}
