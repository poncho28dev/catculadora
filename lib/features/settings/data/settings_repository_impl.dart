import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/math_engine/models/angle_unit.dart';
import '../../../core/platform/key_sound_style.dart';
import '../../../core/theme/app_theme_preference.dart';
import '../../../core/theme/cat_appearance.dart';
import '../../cat_companion/domain/entities/cat_mood.dart';
import '../../pro/domain/pro_policy.dart';
import '../domain/entities/app_language_preference.dart';
import '../domain/entities/app_settings.dart';
import '../domain/entities/number_grouping_style.dart';
import '../domain/repositories/settings_repository.dart';

/// Repositorio en memoria útil para pruebas y arranque sin plugin inicializado.
///
/// Por defecto inicia con `onboardingCompleted: true` para que las pruebas
/// existentes entren directamente a la calculadora, salvo que se especifique
/// un [initial] personalizado (por ejemplo `const AppSettings()` para probar
/// el flujo de primer arranque).
final class InMemorySettingsRepository implements SettingsRepository {
  InMemorySettingsRepository({
    AppSettings initial = const AppSettings(
      languagePreference: AppLanguagePreference.es,
      isPro: true,
      onboardingCompleted: true,
      featureTourCompleted: true,
    ),
  }) : _current = initial;

  AppSettings _current;

  @override
  AppSettings load() => _current;

  @override
  Future<void> save(AppSettings settings) async {
    _current = settings;
  }
}

/// Persistencia 100 % offline de [AppSettings] sobre [SharedPreferences].
final class SharedPreferencesSettingsRepository implements SettingsRepository {
  const SharedPreferencesSettingsRepository(
    this._prefs, {
    this.debugForcePro = false,
  });

  static const String _kTheme = 'settings.theme_preference';
  static const String _kLanguage = 'settings.language_preference';
  static const String _kCatAppearance = 'settings.cat_appearance';
  static const String _kDisabledCatMoods = 'settings.disabled_cat_moods';
  static const String _kIsProUnlocked = 'settings.is_pro_unlocked';
  static const String _kKeySoundStyle = 'settings.key_sound_style';
  static const String _kProfessionalMode = 'settings.professional_mode';
  static const String _kKeepScreenOn = 'settings.keep_screen_on';
  static const String _kAllowRotation = 'settings.allow_rotation';
  static const String _kSoundEnabled = 'settings.sound_enabled';
  static const String _kCatSoundEnabled = 'settings.cat_sound_enabled';
  static const String _kHapticsEnabled = 'settings.haptics_enabled';
  static const String _kAngleUnit = 'settings.default_angle_unit';
  static const String _kGroupingStyle = 'settings.number_grouping_style';
  static const String _kOnboardingCompleted = 'settings.onboarding_completed';
  static const String _kFeatureTourCompleted =
      'settings.feature_tour_completed';
  static const String _kLegacyThousandsSeparator =
      'settings.thousands_separator';

  final SharedPreferences _prefs;

  /// Solo activo en compilaciones `debug` (`kDebugMode`) mediante
  /// `--dart-define=DEBUG_PRO=true`. Nunca persiste `_kIsProUnlocked` ni puede
  /// activarse en builds `--release` o `--profile`.
  final bool debugForcePro;

  bool get _isDebugProActive => kDebugMode && debugForcePro;

  @override
  AppSettings load() {
    final themeName = _prefs.getString(_kTheme);
    final languageName = _prefs.getString(_kLanguage);
    final catName = _prefs.getString(_kCatAppearance);
    final angleName = _prefs.getString(_kAngleUnit);
    final groupingName = _prefs.getString(_kGroupingStyle);
    final keySoundName = _prefs.getString(_kKeySoundStyle);

    final NumberGroupingStyle groupingStyle;
    if (groupingName != null) {
      groupingStyle = NumberGroupingStyle.values.firstWhere(
        (value) => value.name == groupingName,
        orElse: () => NumberGroupingStyle.commaDot,
      );
    } else {
      final legacyEnabled = _prefs.getBool(_kLegacyThousandsSeparator) ?? true;
      groupingStyle = legacyEnabled
          ? NumberGroupingStyle.commaDot
          : NumberGroupingStyle.none;
    }

    final rawDisabledMoods =
        _prefs.getStringList(_kDisabledCatMoods) ?? const <String>[];
    final disabledMoods = Set<CatMood>.unmodifiable(
      CatMood.reactiveMoods.where(
        (mood) => rawDisabledMoods.contains(mood.name),
      ),
    );

    final isPro =
        _isDebugProActive || (_prefs.getBool(_kIsProUnlocked) ?? false);
    final savedCat = CatAppearance.values.firstWhere(
      (value) => value.name == catName,
      orElse: () => CatAppearance.blackCat,
    );
    final effectiveCat = isPro || ProPolicy.isCatCoatFree(savedCat)
        ? savedCat
        : CatAppearance.blackCat;

    return AppSettings(
      themePreference: AppThemePreference.values.firstWhere(
        (value) => value.name == themeName,
        orElse: () => AppThemePreference.system,
      ),
      languagePreference: AppLanguagePreference.values.firstWhere(
        (value) => value.name == languageName,
        orElse: () => AppLanguagePreference.system,
      ),
      catAppearance: effectiveCat,
      disabledCatMoods: disabledMoods,
      isPro: isPro,
      keySoundStyle: KeySoundStyle.values.firstWhere(
        (value) => value.name == keySoundName,
        orElse: () => KeySoundStyle.classic,
      ),
      professionalMode: _prefs.getBool(_kProfessionalMode) ?? false,
      keepScreenOn: _prefs.getBool(_kKeepScreenOn) ?? false,
      allowRotation: _prefs.getBool(_kAllowRotation) ?? true,
      soundEnabled: _prefs.getBool(_kSoundEnabled) ?? false,
      catSoundEnabled:
          _prefs.getBool(_kCatSoundEnabled) ??
          (_prefs.getBool(_kSoundEnabled) ?? false),
      hapticsEnabled: _prefs.getBool(_kHapticsEnabled) ?? true,
      defaultAngleUnit: AngleUnit.values.firstWhere(
        (value) => value.name == angleName,
        orElse: () => AngleUnit.degrees,
      ),
      numberGroupingStyle: groupingStyle,
      onboardingCompleted: _prefs.getBool(_kOnboardingCompleted) ?? false,
      featureTourCompleted: _prefs.getBool(_kFeatureTourCompleted) ?? false,
    );
  }

  @override
  Future<void> save(AppSettings settings) async {
    await Future.wait([
      _prefs.setString(_kTheme, settings.themePreference.name),
      _prefs.setString(_kLanguage, settings.languagePreference.name),
      _prefs.setString(_kCatAppearance, settings.catAppearance.name),
      _prefs.setStringList(
        _kDisabledCatMoods,
        settings.disabledCatMoods
            .where((mood) => !mood.isBaseMood)
            .map((mood) => mood.name)
            .toList(growable: false),
      ),
      if (!_isDebugProActive) _prefs.setBool(_kIsProUnlocked, settings.isPro),
      _prefs.setString(_kKeySoundStyle, settings.keySoundStyle.name),
      _prefs.setBool(_kProfessionalMode, settings.professionalMode),
      _prefs.setBool(_kKeepScreenOn, settings.keepScreenOn),
      _prefs.setBool(_kAllowRotation, settings.allowRotation),
      _prefs.setBool(_kSoundEnabled, settings.soundEnabled),
      _prefs.setBool(_kCatSoundEnabled, settings.catSoundEnabled),
      _prefs.setBool(_kHapticsEnabled, settings.hapticsEnabled),
      _prefs.setString(_kAngleUnit, settings.defaultAngleUnit.name),
      _prefs.setString(_kGroupingStyle, settings.numberGroupingStyle.name),
      _prefs.setBool(_kOnboardingCompleted, settings.onboardingCompleted),
      _prefs.setBool(_kFeatureTourCompleted, settings.featureTourCompleted),
    ]);
  }
}
