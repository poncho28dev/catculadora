import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'cat_appearance.dart';

export 'cat_appearance.dart';

/// Utilidad auxiliar para sugerir una apariencia predeterminada según brillo.
extension CatAppearanceBrightness on CatAppearance {
  static CatAppearance fromBrightness(Brightness brightness) {
    return switch (brightness) {
      Brightness.light => CatAppearance.blackCat,
      Brightness.dark => CatAppearance.whiteCat,
    };
  }
}

/// Extensión de Material 3 que expone los tokens semánticos de Catculador
/// y garantiza la sincronización automática Tema ↔ Mascota.
@immutable
final class CatThemeExtension extends ThemeExtension<CatThemeExtension> {
  const CatThemeExtension({
    required this.catAppearance,
    required this.displaySurface,
    required this.digitKeySurface,
    required this.operatorKeySurface,
    required this.scientificKeySurface,
    required this.actionKeySurface,
    required this.actionKeyForeground,
    required this.equalsKeySurface,
    required this.equalsKeyForeground,
    required this.catFurColor,
    required this.catInnerEarColor,
    required this.catEyeColor,
    required this.catBlushColor,
  });

  /// Construye tokens semánticos de calculadora derivados dinámicamente de la
  /// paleta Material You del sistema operativo (cuando el usuario elige Sistema).
  factory CatThemeExtension.fromColorScheme(ColorScheme scheme) {
    final isDark = scheme.brightness == Brightness.dark;
    final baseCat = isDark ? dark : light;
    return CatThemeExtension(
      catAppearance: CatAppearanceBrightness.fromBrightness(scheme.brightness),
      displaySurface: scheme.surfaceContainerLow,
      digitKeySurface: scheme.surfaceContainerHigh,
      operatorKeySurface: scheme.secondaryContainer,
      scientificKeySurface: scheme.surfaceContainerLow,
      actionKeySurface: scheme.tertiaryContainer,
      actionKeyForeground: scheme.onTertiaryContainer,
      equalsKeySurface: scheme.primary,
      equalsKeyForeground: scheme.onPrimary,
      catFurColor: baseCat.catFurColor,
      catInnerEarColor: baseCat.catInnerEarColor,
      catEyeColor: baseCat.catEyeColor,
      catBlushColor: baseCat.catBlushColor,
    );
  }

  static const CatThemeExtension light = CatThemeExtension(
    catAppearance: CatAppearance.blackCat,
    displaySurface: AppColors.lightSurfaceLowest,
    digitKeySurface: AppColors.lightSurface,
    operatorKeySurface: AppColors.lightSurfaceHigh,
    scientificKeySurface: AppColors.lightSurfaceLowest,
    actionKeySurface: AppColors.lightErrorContainer,
    actionKeyForeground: AppColors.lightOnErrorContainer,
    equalsKeySurface: AppColors.lightEqualsAccent,
    equalsKeyForeground: AppColors.lightOnEqualsAccent,
    catFurColor: AppColors.blackCatFur,
    catInnerEarColor: AppColors.blackCatInnerEar,
    catEyeColor: AppColors.blackCatEyes,
    catBlushColor: AppColors.blackCatBlush,
  );

  static const CatThemeExtension dark = CatThemeExtension(
    catAppearance: CatAppearance.whiteCat,
    displaySurface: AppColors.darkSurfaceLowest,
    digitKeySurface: AppColors.darkSurface,
    operatorKeySurface: AppColors.darkSurfaceHigh,
    scientificKeySurface: AppColors.darkSurfaceLowest,
    actionKeySurface: AppColors.darkErrorContainer,
    actionKeyForeground: AppColors.darkOnErrorContainer,
    equalsKeySurface: AppColors.darkAccent,
    equalsKeyForeground: AppColors.darkOnAccent,
    catFurColor: AppColors.whiteCatFur,
    catInnerEarColor: AppColors.whiteCatInnerEar,
    catEyeColor: AppColors.whiteCatEyes,
    catBlushColor: AppColors.whiteCatBlush,
  );

  final CatAppearance catAppearance;
  final Color displaySurface;
  final Color digitKeySurface;
  final Color operatorKeySurface;
  final Color scientificKeySurface;
  final Color actionKeySurface;
  final Color actionKeyForeground;
  final Color equalsKeySurface;
  final Color equalsKeyForeground;
  final Color catFurColor;
  final Color catInnerEarColor;
  final Color catEyeColor;
  final Color catBlushColor;

  @override
  CatThemeExtension copyWith({
    CatAppearance? catAppearance,
    Color? displaySurface,
    Color? digitKeySurface,
    Color? operatorKeySurface,
    Color? scientificKeySurface,
    Color? actionKeySurface,
    Color? actionKeyForeground,
    Color? equalsKeySurface,
    Color? equalsKeyForeground,
    Color? catFurColor,
    Color? catInnerEarColor,
    Color? catEyeColor,
    Color? catBlushColor,
  }) {
    return CatThemeExtension(
      catAppearance: catAppearance ?? this.catAppearance,
      displaySurface: displaySurface ?? this.displaySurface,
      digitKeySurface: digitKeySurface ?? this.digitKeySurface,
      operatorKeySurface: operatorKeySurface ?? this.operatorKeySurface,
      scientificKeySurface: scientificKeySurface ?? this.scientificKeySurface,
      actionKeySurface: actionKeySurface ?? this.actionKeySurface,
      actionKeyForeground: actionKeyForeground ?? this.actionKeyForeground,
      equalsKeySurface: equalsKeySurface ?? this.equalsKeySurface,
      equalsKeyForeground: equalsKeyForeground ?? this.equalsKeyForeground,
      catFurColor: catFurColor ?? this.catFurColor,
      catInnerEarColor: catInnerEarColor ?? this.catInnerEarColor,
      catEyeColor: catEyeColor ?? this.catEyeColor,
      catBlushColor: catBlushColor ?? this.catBlushColor,
    );
  }

  @override
  CatThemeExtension lerp(
    covariant ThemeExtension<CatThemeExtension>? other,
    double t,
  ) {
    if (other is! CatThemeExtension) {
      return this;
    }
    return CatThemeExtension(
      catAppearance: t < 0.5 ? catAppearance : other.catAppearance,
      displaySurface: Color.lerp(displaySurface, other.displaySurface, t)!,
      digitKeySurface: Color.lerp(digitKeySurface, other.digitKeySurface, t)!,
      operatorKeySurface: Color.lerp(
        operatorKeySurface,
        other.operatorKeySurface,
        t,
      )!,
      scientificKeySurface: Color.lerp(
        scientificKeySurface,
        other.scientificKeySurface,
        t,
      )!,
      actionKeySurface: Color.lerp(
        actionKeySurface,
        other.actionKeySurface,
        t,
      )!,
      actionKeyForeground: Color.lerp(
        actionKeyForeground,
        other.actionKeyForeground,
        t,
      )!,
      equalsKeySurface: Color.lerp(
        equalsKeySurface,
        other.equalsKeySurface,
        t,
      )!,
      equalsKeyForeground: Color.lerp(
        equalsKeyForeground,
        other.equalsKeyForeground,
        t,
      )!,
      catFurColor: Color.lerp(catFurColor, other.catFurColor, t)!,
      catInnerEarColor: Color.lerp(
        catInnerEarColor,
        other.catInnerEarColor,
        t,
      )!,
      catEyeColor: Color.lerp(catEyeColor, other.catEyeColor, t)!,
      catBlushColor: Color.lerp(catBlushColor, other.catBlushColor, t)!,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is CatThemeExtension &&
            other.catAppearance == catAppearance &&
            other.displaySurface == displaySurface &&
            other.digitKeySurface == digitKeySurface &&
            other.operatorKeySurface == operatorKeySurface &&
            other.scientificKeySurface == scientificKeySurface &&
            other.actionKeySurface == actionKeySurface &&
            other.actionKeyForeground == actionKeyForeground &&
            other.equalsKeySurface == equalsKeySurface &&
            other.equalsKeyForeground == equalsKeyForeground &&
            other.catFurColor == catFurColor &&
            other.catInnerEarColor == catInnerEarColor &&
            other.catEyeColor == catEyeColor &&
            other.catBlushColor == catBlushColor);
  }

  @override
  int get hashCode => Object.hash(
    catAppearance,
    displaySurface,
    digitKeySurface,
    operatorKeySurface,
    scientificKeySurface,
    actionKeySurface,
    actionKeyForeground,
    equalsKeySurface,
    equalsKeyForeground,
    catFurColor,
    catInnerEarColor,
    catEyeColor,
    catBlushColor,
  );
}

extension CatThemeContext on BuildContext {
  CatThemeExtension get catTheme {
    final extension = Theme.of(this).extension<CatThemeExtension>();
    assert(
      extension != null,
      'CatThemeExtension no está registrada en el ThemeData activo.',
    );
    return extension ??
        (Theme.of(this).brightness == Brightness.dark
            ? CatThemeExtension.dark
            : CatThemeExtension.light);
  }
}
