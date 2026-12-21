import 'package:flutter/material.dart';

import '../platform/system_palette_service.dart';
import 'app_colors.dart';
import 'app_typography.dart';
import 'cat_theme_extension.dart';

/// Constructor de temas Material 3 para Catculador con soporte nativo para
/// Predictive Back Gesture en Android y Principio de Contraste Inverso.
abstract final class AppTheme {
  static const PageTransitionsTheme _pageTransitions = PageTransitionsTheme(
    builders: <TargetPlatform, PageTransitionsBuilder>{
      TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
    },
  );

  /// Tema Claro: paleta pastel cálida/crema (o paleta dinámica Material You si
  /// [systemPalette] está presente al usar el tema del Sistema).
  static ThemeData light({
    bool useGoogleFonts = true,
    SystemDynamicPalette? systemPalette,
  }) {
    if (systemPalette != null) {
      final dynamicScheme = ColorScheme.fromSeed(
        seedColor: systemPalette.accent1,
        secondary: systemPalette.accent2,
        tertiary: systemPalette.accent3,
      );
      return _buildTheme(
        colorScheme: dynamicScheme,
        catExtension: CatThemeExtension.fromColorScheme(dynamicScheme),
        useGoogleFonts: useGoogleFonts,
      );
    }

    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.lightAccent,
      onPrimary: AppColors.lightOnAccent,
      primaryContainer: AppColors.lightSurfaceHigh,
      onPrimaryContainer: AppColors.lightTextPrimary,
      secondary: AppColors.lightSurfaceHigh,
      onSecondary: AppColors.lightTextPrimary,
      secondaryContainer: AppColors.lightSelectionContainer,
      onSecondaryContainer: AppColors.lightTextPrimary,
      tertiary: AppColors.blackCatFur,
      onTertiary: AppColors.lightBackground,
      error: AppColors.lightError,
      onError: Colors.white,
      errorContainer: AppColors.lightErrorContainer,
      onErrorContainer: AppColors.lightOnErrorContainer,
      surface: AppColors.lightBackground,
      onSurface: AppColors.lightTextPrimary,
      onSurfaceVariant: AppColors.lightTextSecondary,
      surfaceContainerLowest: AppColors.lightSurfaceLowest,
      surfaceContainerLow: AppColors.lightBackground,
      surfaceContainer: AppColors.lightSurface,
      surfaceContainerHigh: AppColors.lightSurfaceHigh,
      surfaceContainerHighest: AppColors.lightSurfaceHigh,
      outline: AppColors.lightOutline,
      outlineVariant: AppColors.lightSurfaceHigh,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      catExtension: CatThemeExtension.light,
      useGoogleFonts: useGoogleFonts,
    );
  }

  /// Tema Oscuro: paleta oscura/AMOLED (o paleta dinámica Material You si
  /// [systemPalette] está presente al usar el tema del Sistema).
  static ThemeData dark({
    bool useGoogleFonts = true,
    SystemDynamicPalette? systemPalette,
  }) {
    if (systemPalette != null) {
      final dynamicScheme = ColorScheme.fromSeed(
        seedColor: systemPalette.accent1,
        secondary: systemPalette.accent2,
        tertiary: systemPalette.accent3,
        brightness: Brightness.dark,
      );
      return _buildTheme(
        colorScheme: dynamicScheme,
        catExtension: CatThemeExtension.fromColorScheme(dynamicScheme),
        useGoogleFonts: useGoogleFonts,
      );
    }

    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.darkAccent,
      onPrimary: AppColors.darkOnAccent,
      primaryContainer: AppColors.darkSurfaceHigh,
      onPrimaryContainer: AppColors.darkTextPrimary,
      secondary: AppColors.darkSurfaceHigh,
      onSecondary: AppColors.darkTextPrimary,
      secondaryContainer: AppColors.darkSelectionContainer,
      onSecondaryContainer: AppColors.darkTextPrimary,
      tertiary: AppColors.whiteCatFur,
      onTertiary: AppColors.darkBackground,
      error: AppColors.darkError,
      onError: AppColors.darkBackground,
      errorContainer: AppColors.darkErrorContainer,
      onErrorContainer: AppColors.darkOnErrorContainer,
      surface: AppColors.darkBackground,
      onSurface: AppColors.darkTextPrimary,
      onSurfaceVariant: AppColors.darkTextSecondary,
      surfaceContainerLowest: AppColors.darkSurfaceLowest,
      surfaceContainerLow: AppColors.darkBackground,
      surfaceContainer: AppColors.darkSurface,
      surfaceContainerHigh: AppColors.darkSurfaceHigh,
      surfaceContainerHighest: AppColors.darkSurfaceHigh,
      outline: AppColors.darkOutline,
      outlineVariant: AppColors.darkSurfaceHigh,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      catExtension: CatThemeExtension.dark,
      useGoogleFonts: useGoogleFonts,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required CatThemeExtension catExtension,
    required bool useGoogleFonts,
  }) {
    final textTheme = AppTypography.buildTextTheme(
      primaryTextColor: colorScheme.onSurface,
      secondaryTextColor: colorScheme.onSurfaceVariant,
      useGoogleFonts: useGoogleFonts,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: colorScheme.brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      textTheme: textTheme,
      pageTransitionsTheme: _pageTransitions,
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: colorScheme.onSurface,
        titleTextStyle: textTheme.titleLarge,
      ),
      cardTheme: CardThemeData(
        color: colorScheme.surfaceContainer,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      extensions: <ThemeExtension<dynamic>>[catExtension],
    );
  }
}
