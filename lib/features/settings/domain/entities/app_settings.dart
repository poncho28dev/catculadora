import '../../../../core/math_engine/models/angle_unit.dart';
import '../../../../core/monetization/pro_policy.dart';
import '../../../../core/theme/app_theme_preference.dart';
import '../../../../core/theme/cat_appearance.dart';
import '../../../cat_companion/domain/entities/cat_mood.dart';
import 'app_language_preference.dart';
import 'number_grouping_style.dart';

/// Configuración global del usuario persistida localmente (100 % offline).
final class AppSettings {
  const AppSettings({
    this.themePreference = AppThemePreference.system,
    this.languagePreference = AppLanguagePreference.system,
    this.catAppearance = CatAppearance.blackCat,
    this.disabledCatMoods = const <CatMood>{},
    this.isPro = false,
    this.keySoundStyle = KeySoundStyle.classic,
    this.professionalMode = false,
    this.keepScreenOn = false,
    this.allowRotation = true,
    this.soundEnabled = false,
    this.catSoundEnabled = false,
    this.hapticsEnabled = true,
    this.defaultAngleUnit = AngleUnit.degrees,
    this.numberGroupingStyle = NumberGroupingStyle.commaDot,
    this.onboardingCompleted = false,
    this.featureTourCompleted = false,
  });

  final AppThemePreference themePreference;
  final AppLanguagePreference languagePreference;
  final CatAppearance catAppearance;
  final Set<CatMood> disabledCatMoods;
  final bool isPro;
  final KeySoundStyle keySoundStyle;
  final bool professionalMode;
  final bool keepScreenOn;
  final bool allowRotation;
  final bool soundEnabled;
  final bool catSoundEnabled;
  final bool hapticsEnabled;
  final AngleUnit defaultAngleUnit;
  final NumberGroupingStyle numberGroupingStyle;
  final bool onboardingCompleted;
  final bool featureTourCompleted;

  bool get thousandsSeparator =>
      effectiveNumberGroupingStyle != NumberGroupingStyle.none;

  bool get anySoundEnabled => soundEnabled || catSoundEnabled;

  bool get effectiveKeepScreenOn => isPro && keepScreenOn;

  KeySoundStyle get effectiveKeySoundStyle =>
      isPro ? keySoundStyle : KeySoundStyle.classic;

  NumberGroupingStyle get effectiveNumberGroupingStyle =>
      isPro ? numberGroupingStyle : NumberGroupingStyle.commaDot;

  Set<CatMood> get effectiveDisabledCatMoods =>
      isPro ? disabledCatMoods : const <CatMood>{};

  bool isCatMoodEnabled(CatMood mood) =>
      mood.isBaseMood || !effectiveDisabledCatMoods.contains(mood);

  bool get anyReactiveCatMoodEnabled =>
      CatMood.reactiveMoods.any(isCatMoodEnabled);

  bool get allReactiveCatMoodsEnabled =>
      CatMood.reactiveMoods.every(isCatMoodEnabled);

  int get enabledReactiveCatMoodCount =>
      CatMood.reactiveMoods.where(isCatMoodEnabled).length;

  AppSettings copyWith({
    AppThemePreference? themePreference,
    AppLanguagePreference? languagePreference,
    CatAppearance? catAppearance,
    Set<CatMood>? disabledCatMoods,
    bool? isPro,
    KeySoundStyle? keySoundStyle,
    bool? professionalMode,
    bool? keepScreenOn,
    bool? allowRotation,
    bool? soundEnabled,
    bool? catSoundEnabled,
    bool? hapticsEnabled,
    AngleUnit? defaultAngleUnit,
    NumberGroupingStyle? numberGroupingStyle,
    bool? onboardingCompleted,
    bool? featureTourCompleted,
  }) {
    return AppSettings(
      themePreference: themePreference ?? this.themePreference,
      languagePreference: languagePreference ?? this.languagePreference,
      catAppearance: catAppearance ?? this.catAppearance,
      disabledCatMoods: disabledCatMoods ?? this.disabledCatMoods,
      isPro: isPro ?? this.isPro,
      keySoundStyle: keySoundStyle ?? this.keySoundStyle,
      professionalMode: professionalMode ?? this.professionalMode,
      keepScreenOn: keepScreenOn ?? this.keepScreenOn,
      allowRotation: allowRotation ?? this.allowRotation,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      catSoundEnabled: catSoundEnabled ?? this.catSoundEnabled,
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
            other.languagePreference == languagePreference &&
            other.catAppearance == catAppearance &&
            _setEquals(other.disabledCatMoods, disabledCatMoods) &&
            other.isPro == isPro &&
            other.keySoundStyle == keySoundStyle &&
            other.professionalMode == professionalMode &&
            other.keepScreenOn == keepScreenOn &&
            other.allowRotation == allowRotation &&
            other.soundEnabled == soundEnabled &&
            other.catSoundEnabled == catSoundEnabled &&
            other.hapticsEnabled == hapticsEnabled &&
            other.defaultAngleUnit == defaultAngleUnit &&
            other.numberGroupingStyle == numberGroupingStyle &&
            other.onboardingCompleted == onboardingCompleted &&
            other.featureTourCompleted == featureTourCompleted);
  }

  @override
  int get hashCode => Object.hash(
    themePreference,
    languagePreference,
    catAppearance,
    Object.hashAllUnordered(disabledCatMoods),
    isPro,
    keySoundStyle,
    professionalMode,
    keepScreenOn,
    allowRotation,
    soundEnabled,
    catSoundEnabled,
    hapticsEnabled,
    defaultAngleUnit,
    numberGroupingStyle,
    onboardingCompleted,
    featureTourCompleted,
  );

  static bool _setEquals(Set<CatMood> a, Set<CatMood> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (final value in a) {
      if (!b.contains(value)) return false;
    }
    return true;
  }
}
