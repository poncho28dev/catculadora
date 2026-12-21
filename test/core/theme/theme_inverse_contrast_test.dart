import 'package:catculador/app/app.dart';
import 'package:catculador/core/platform/platform.dart';
import 'package:catculador/core/theme/theme.dart';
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
  group('Principio de Contraste Inverso y Paletas Oficiales', () {
    test('Tema Claro usa paleta crema cálida y activa Gato Negro', () {
      final theme = AppTheme.light(useGoogleFonts: false);
      final catExt = theme.extension<CatThemeExtension>();

      expect(catExt, isNotNull);
      expect(catExt!.catAppearance, CatAppearance.blackCat);
      expect(theme.colorScheme.surface, const Color(0xFFFFF3E2));
      expect(theme.colorScheme.surfaceContainer, const Color(0xFFFFE2BC));
      expect(
        theme.colorScheme.secondaryContainer,
        AppColors.lightSelectionContainer,
      );
      expect(
        theme.colorScheme.secondaryContainer,
        isNot(theme.colorScheme.surfaceContainer),
      );
      expect(theme.colorScheme.primary, AppColors.lightAccent);
      expect(catExt.equalsKeySurface, AppColors.lightEqualsAccent);
      expect(theme.colorScheme.onSurface, const Color(0xFF2D241E));
    });

    test('Tema Oscuro usa paleta AMOLED oscura y activa Gato Blanco', () {
      final theme = AppTheme.dark(useGoogleFonts: false);
      final catExt = theme.extension<CatThemeExtension>();

      expect(catExt, isNotNull);
      expect(catExt!.catAppearance, CatAppearance.whiteCat);
      expect(theme.colorScheme.surface, const Color(0xFF16151C));
      expect(theme.colorScheme.surfaceContainer, const Color(0xFF23212D));
      expect(
        theme.colorScheme.secondaryContainer,
        AppColors.darkSelectionContainer,
      );
      expect(
        theme.colorScheme.secondaryContainer,
        isNot(theme.colorScheme.surfaceContainer),
      );
      expect(theme.colorScheme.primary, AppColors.darkAccent);
      expect(theme.colorScheme.onSurface, const Color(0xFFF4F0FF));
    });

    test(
      'AppThemePreference.system resuelve la mascota según brillo del SO',
      () {
        expect(
          AppThemePreference.system.resolveCatAppearance(Brightness.light),
          CatAppearance.blackCat,
        );
        expect(
          AppThemePreference.system.resolveCatAppearance(Brightness.dark),
          CatAppearance.whiteCat,
        );
        expect(
          AppThemePreference.light.resolveCatAppearance(Brightness.dark),
          CatAppearance.blackCat,
        );
        expect(
          AppThemePreference.dark.resolveCatAppearance(Brightness.light),
          CatAppearance.whiteCat,
        );
      },
    );

    test(
      'Tipografía numérica usa JetBrains Mono con FontFeature.tabularFigures',
      () {
        final theme = AppTheme.light(useGoogleFonts: false);
        final displayLarge = theme.textTheme.displayLarge!;
        final bodyLarge = theme.textTheme.bodyLarge!;

        expect(displayLarge.fontFamily, 'JetBrains Mono');
        expect(
          displayLarge.fontFeatures,
          contains(const FontFeature.tabularFigures()),
        );
        expect(bodyLarge.fontFamily, 'Nunito');
      },
    );

    testWidgets(
      'Cambiar tema mantiene el color elegido del gato y el usuario puede elegir otro color',
      (tester) async {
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

        // Por defecto el gato inicial es Gato negro y no hay botón de tema en cabecera.
        expect(find.bySemanticsLabel(RegExp('Gato negro')), findsOneWidget);
        expect(find.byKey(const ValueKey('cycle_theme_button')), findsNothing);

        // Abrir Ajustes -> Apariencia y Pantalla, cambiar tema a Oscuro -> el gato NO cambia.
        await tester.tap(find.byKey(const ValueKey('open_settings_button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('settings_nav_appearance')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Oscuro'));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(find.text('Gato negro'), findsOneWidget);

        // Abrir Mascota y Color, elegir Gato naranja y volver a la calculadora.
        await tester.tap(find.byKey(const ValueKey('settings_nav_cat')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('cat_color_orangeCat')));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        await tester.tap(find.byType(BackButton));
        await tester.pumpAndSettle();
        expect(find.bySemanticsLabel(RegExp('Gato naranja')), findsOneWidget);
      },
    );

    testWidgets(
      'Tema Sistema aplica la paleta dinámica del SO y Claro/Oscuro conservan las paletas oficiales',
      (tester) async {
        addTearDown(tester.view.reset);
        tester.view.devicePixelRatio = 1.0;
        tester.view.physicalSize = const Size(390, 844);
        tester.platformDispatcher.platformBrightnessTestValue =
            Brightness.light;
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

        const mockSystemPalette = SystemDynamicPalette(
          accent1: Color(0xFF006D77),
          accent2: Color(0xFF83C5BE),
          accent3: Color(0xFFE29578),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              initialSystemPaletteProvider.overrideWithValue(mockSystemPalette),
              hapticServiceProvider.overrideWithValue(_NoopHapticService()),
              soundServiceProvider.overrideWithValue(_NoopSoundService()),
            ],
            child: const CatculadorApp(),
          ),
        );
        await tester.pumpAndSettle();

        // Con Sistema activo -> usa paleta dinámica derivada del SO (no la crema oficial).
        final systemTheme = Theme.of(tester.element(find.text('Catculadora')));
        expect(systemTheme.colorScheme.primary, isNot(AppColors.lightAccent));
        expect(
          systemTheme.colorScheme.surface,
          isNot(AppColors.lightBackground),
        );
        expect(
          systemTheme.extension<CatThemeExtension>()?.equalsKeySurface,
          systemTheme.colorScheme.primary,
        );

        // Cambiar a Claro explícito -> vuelve a la paleta crema oficial de Catculadora.
        await tester.tap(find.byKey(const ValueKey('open_settings_button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('settings_nav_appearance')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Claro'));
        await tester.pumpAndSettle();

        final lightExplicitTheme = Theme.of(
          tester.element(find.text('Apariencia y Pantalla')),
        );
        expect(lightExplicitTheme.colorScheme.primary, AppColors.lightAccent);
        expect(
          lightExplicitTheme.colorScheme.surface,
          AppColors.lightBackground,
        );

        // Cambiar a Oscuro explícito -> usa la paleta AMOLED oficial.
        await tester.tap(find.text('Oscuro'));
        await tester.pumpAndSettle();
        final darkExplicitTheme = Theme.of(
          tester.element(find.text('Apariencia y Pantalla')),
        );
        expect(darkExplicitTheme.colorScheme.primary, AppColors.darkAccent);
        expect(darkExplicitTheme.colorScheme.surface, AppColors.darkBackground);

        // Volver a Sistema -> reactiva la paleta dinámica del sistema.
        await tester.tap(
          find.descendant(
            of: find.byKey(const ValueKey('settings_theme_segmented')),
            matching: find.text('Sistema'),
          ),
        );
        await tester.pumpAndSettle();
        final backToSystemTheme = Theme.of(
          tester.element(find.text('Apariencia y Pantalla')),
        );
        expect(
          backToSystemTheme.colorScheme.primary,
          isNot(AppColors.lightAccent),
        );
      },
    );
  });
}
