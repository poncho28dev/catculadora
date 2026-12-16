import 'package:catculador/app/app.dart';
import 'package:catculador/core/platform/platform.dart';
import 'package:catculador/core/theme/cat_appearance.dart';
import 'package:catculador/features/cat_companion/presentation/widgets/cat_avatar_widget.dart';
import 'package:catculador/features/settings/domain/entities/number_grouping_style.dart';
import 'package:catculador/features/settings/presentation/providers/settings_providers.dart';
import 'package:catculador/features/settings/presentation/screens/appearance_settings_screen.dart';
import 'package:catculador/features/settings/presentation/screens/audio_haptics_settings_screen.dart';
import 'package:catculador/features/settings/presentation/screens/calculation_settings_screen.dart';
import 'package:catculador/features/settings/presentation/screens/cat_companion_settings_screen.dart';
import 'package:catculador/features/settings/presentation/screens/privacy_policy_screen.dart';
import 'package:catculador/features/settings/presentation/screens/settings_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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

final class _FakeScreenAwakeService implements ScreenAwakeService {
  final List<bool> calls = <bool>[];

  @override
  Future<void> setKeepScreenOn({required bool enabled}) async {
    calls.add(enabled);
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
        final fakeExternalLink = _FakeExternalLinkService();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              hapticServiceProvider.overrideWithValue(_NoopHapticService()),
              soundServiceProvider.overrideWithValue(_NoopSoundService()),
              screenAwakeServiceProvider.overrideWithValue(fakeScreenAwake),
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
        // Volver a desactivar Modo Profesional para continuar
        await tester.ensureVisible(proSwitch);
        await tester.pumpAndSettle();
        await tester.tap(proSwitch);
        await tester.pumpAndSettle();
        await tester.pageBack();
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

        await tester.tap(
          find.byKey(const ValueKey('settings_keep_screen_on_switch')),
        );
        await tester.pumpAndSettle();
        expect(container.read(settingsControllerProvider).keepScreenOn, isTrue);
        expect(fakeScreenAwake.calls.last, isTrue);
        await tester.pageBack();
        await tester.pumpAndSettle();

        // 3. Subpantalla Sonido y Vibración
        await tester.tap(find.byKey(const ValueKey('settings_nav_audio')));
        await tester.pumpAndSettle();
        expect(find.byType(AudioHapticsSettingsScreen), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('settings_sound_switch')));
        await tester.pumpAndSettle();
        expect(container.read(settingsControllerProvider).soundEnabled, isTrue);
        await tester.pageBack();
        await tester.pumpAndSettle();

        // 4. Subpantalla Cálculo y Formato
        await tester.tap(
          find.byKey(const ValueKey('settings_nav_calculation')),
        );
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
        await tester.pageBack();
        await tester.pumpAndSettle();

        // 5. Subpantalla Política de privacidad (100 % offline)
        final privacyTile = find.byKey(const ValueKey('settings_nav_privacy'));
        await tester.scrollUntilVisible(
          privacyTile,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(privacyTile);
        await tester.pumpAndSettle();
        await tester.tap(privacyTile);
        await tester.pumpAndSettle();

        expect(find.byType(PrivacyPolicyScreen), findsOneWidget);
        expect(find.text('Tu privacidad es total'), findsOneWidget);
        expect(find.text(PrivacyPolicyScreen.privacyPolicyUrl), findsOneWidget);

        final openUrlButton = find.byKey(
          const ValueKey('open_privacy_url_button'),
        );
        await tester.ensureVisible(openUrlButton);
        await tester.pumpAndSettle();
        await tester.tap(openUrlButton);
        await tester.pumpAndSettle();
        expect(fakeExternalLink.openedUrls, <String>[
          PrivacyPolicyScreen.privacyPolicyUrl,
        ]);

        String? copiedClipboardText;
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          (call) async {
            if (call.method == 'Clipboard.setData') {
              copiedClipboardText =
                  (call.arguments as Map<dynamic, dynamic>)['text'] as String?;
            }
            return null;
          },
        );
        addTearDown(() {
          tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
            SystemChannels.platform,
            null,
          );
        });

        final copyUrlButton = find.byKey(
          const ValueKey('copy_privacy_url_button'),
        );
        await tester.ensureVisible(copyUrlButton);
        await tester.pumpAndSettle();
        await tester.tap(copyUrlButton);
        await tester.pumpAndSettle();
        expect(copiedClipboardText, PrivacyPolicyScreen.privacyPolicyUrl);
        expect(find.text('Enlace copiado al portapapeles'), findsOneWidget);

        final section1 = find.text('1. Datos que recopilamos');
        await tester.scrollUntilVisible(
          section1,
          200,
          scrollable: find.byType(Scrollable).last,
        );
        expect(section1, findsOneWidget);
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
        final offlineTile = find.text('Catculadora • 100 % Gratis y Offline');
        await tester.scrollUntilVisible(
          offlineTile,
          200,
          scrollable: find.byType(Scrollable).last,
        );
        expect(offlineTile, findsOneWidget);

        expect(tester.takeException(), isNull);
      },
    );
  });
}
