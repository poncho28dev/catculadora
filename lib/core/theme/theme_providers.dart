import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

/// Controlador reactivo de la preferencia de tema (`Light` / `Dark` / `System`).
final class ThemePreferenceNotifier extends Notifier<AppThemePreference> {
  @override
  AppThemePreference build() => AppThemePreference.system;

  void setPreference(AppThemePreference preference) {
    state = preference;
  }

  void cycle() {
    state = switch (state) {
      AppThemePreference.system => AppThemePreference.light,
      AppThemePreference.light => AppThemePreference.dark,
      AppThemePreference.dark => AppThemePreference.system,
    };
  }
}

final themePreferenceProvider =
    NotifierProvider<ThemePreferenceNotifier, AppThemePreference>(
      ThemePreferenceNotifier.new,
    );

final themeModeProvider = Provider<ThemeMode>((ref) {
  return ref.watch(themePreferenceProvider).toThemeMode();
});
