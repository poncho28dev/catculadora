import '../../../../core/math_engine/models/angle_unit.dart';
import '../../../../core/theme/app_theme_preference.dart';
import '../../../../core/theme/cat_appearance.dart';
import 'number_grouping_style.dart';

/// Configuración global del usuario persistida localmente (100 % offline).
final class AppSettings {
  const AppSettings({
    this.themePreference = AppThemePreference.system,
    this.catAppearance = CatAppearance.blackCat,
    this.professionalMode = false,
    this.keepScreenOn = false,
    this.soundEnabled = false,
    this.hapticsEnabled = true,
    this.defaultAngleUnit = AngleUnit.degrees,
    this.numberGroupingStyle = NumberGroupingStyle.commaDot,
    this.onboardingCompleted = false,
    this.featureTourCompleted = false,
  });

  final AppThemePreference themePreference;
  final CatAppearance catAppearance;
  final bool professionalMode;
  final bool keepScreenOn;
  final bool soundEnabled;
  final bool hapticsEnabled;
  final AngleUnit defaultAngleUnit;
  final NumberGroupingStyle numberGroupingStyle;
  final bool onboardingCompleted;
  final bool featureTourCompleted;

  bool get thousandsSeparator =>
      numberGroupingStyle != NumberGroupingStyle.none;

  AppSettings copyWith({
    AppThemePreference? themePreference,
    CatAppearance? catAppearance,
    bool? professionalMode,
    bool? keepScreenOn,
    bool? soundEnabled,
    bool? hapticsEnabled,
    AngleUnit? defaultAngleUnit,
    NumberGroupingStyle? numberGroupingStyle,
    bool? onboardingCompleted,
    bool? featureTourCompleted,
  }) {
    return AppSettings(
      themePreference: themePreference ?? this.themePreference,
      catAppearance: catAppearance ?? this.catAppearance,
      professionalMode: professionalMode ?? this.professionalMode,
      keepScreenOn: keepScreenOn ?? this.keepScreenOn,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      defaultAngleUnit: defaultAngleUnit ?? this.defaultAngleUnit,
      numberGroupingStyle: numberGroupingStyle ?? this.numberGroupingStyle,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      featureTourCompleted: featureTourCompleted ?? this.featureTourCompleted,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is AppSettings &&
            other.themePreference == themePreference &&
            other.catAppearance == catAppearance &&
            other.professionalMode == professionalMode &&
            other.keepScreenOn == keepScreenOn &&
            other.soundEnabled == soundEnabled &&
            other.hapticsEnabled == hapticsEnabled &&
            other.defaultAngleUnit == defaultAngleUnit &&
            other.numberGroupingStyle == numberGroupingStyle &&
            other.onboardingCompleted == onboardingCompleted &&
            other.featureTourCompleted == featureTourCompleted);
  }

  @override
  int get hashCode => Object.hash(
    themePreference,
    catAppearance,
    professionalMode,
    keepScreenOn,
    soundEnabled,
    hapticsEnabled,
    defaultAngleUnit,
    numberGroupingStyle,
    onboardingCompleted,
    featureTourCompleted,
  );
}
