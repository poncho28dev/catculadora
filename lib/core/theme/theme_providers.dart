import 'package:flutter/material.dart';

import 'app_theme_preference.dart';
import 'cat_theme_extension.dart';

export 'app_theme_preference.dart';

extension AppThemePreferenceFlutter on AppThemePreference {
  ThemeMode toThemeMode() {
    return switch (this) {
      AppThemePreference.system => ThemeMode.system,
      AppThemePreference.light => ThemeMode.light,
      AppThemePreference.dark => ThemeMode.dark,
    };
  }

  /// Resuelve el brillo efectivo dada la configuración actual de Android.
  Brightness resolveEffectiveBrightness(Brightness platformBrightness) {
    return switch (this) {
      AppThemePreference.system => platformBrightness,
      AppThemePreference.light => Brightness.light,
      AppThemePreference.dark => Brightness.dark,
    };
  }

  /// Resuelve la mascota sugerida para el brillo efectivo del sistema.
  CatAppearance resolveCatAppearance(Brightness platformBrightness) {
    final effective = resolveEffectiveBrightness(platformBrightness);
    return CatAppearanceBrightness.fromBrightness(effective);
  }
}
