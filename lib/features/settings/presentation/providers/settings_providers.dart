import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/math_engine/models/angle_unit.dart';
import '../../../../core/monetization/pro_policy.dart';
import '../../../../core/platform/platform_providers.dart';
import '../../../../core/theme/cat_appearance.dart';
import '../../../../core/theme/theme_providers.dart';
import '../../../cat_companion/domain/entities/cat_mood.dart';
import '../../data/settings_repository_impl.dart';
import '../../domain/entities/app_language_preference.dart';
import '../../domain/entities/app_settings.dart';
import '../../domain/entities/number_grouping_style.dart';
import '../../domain/repositories/settings_repository.dart';

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return InMemorySettingsRepository();
});

final class SettingsController extends Notifier<AppSettings> {
  @override
  AppSettings build() {
    final repository = ref.watch(settingsRepositoryProvider);
    final loaded = repository.load();
    unawaited(
      ref
          .read(screenAwakeServiceProvider)
          .setKeepScreenOn(enabled: loaded.effectiveKeepScreenOn),
    );
    unawaited(
      ref
          .read(screenOrientationServiceProvider)
          .setAllowRotation(allowed: loaded.allowRotation),
    );
    return loaded;
  }

  void setThemePreference(AppThemePreference preference) {
    _update(state.copyWith(themePreference: preference));
    ref.read(themePreferenceProvider.notifier).setPreference(preference);
  }

  void setLanguagePreference(AppLanguagePreference preference) {
    _update(state.copyWith(languagePreference: preference));
  }

  void cycleThemePreference() {
    final next = switch (state.themePreference) {
      AppThemePreference.system => AppThemePreference.light,
      AppThemePreference.light => AppThemePreference.dark,
      AppThemePreference.dark => AppThemePreference.system,
    };
    setThemePreference(next);
  }

  void setCatAppearance(CatAppearance appearance) {
    _update(state.copyWith(catAppearance: appearance));
  }

  void setCatMoodEnabled(CatMood mood, bool enabled) {
    if (mood.isBaseMood) {
      return;
    }
    final nextDisabled = Set<CatMood>.from(state.disabledCatMoods);
    if (enabled) {
      nextDisabled.remove(mood);
    } else {
      nextDisabled.add(mood);
    }
    _update(
      state.copyWith(disabledCatMoods: Set<CatMood>.unmodifiable(nextDisabled)),
    );
  }

  void setAllReactiveCatMoodsEnabled(bool enabled) {
    _update(
      state.copyWith(
        disabledCatMoods: enabled ? const <CatMood>{} : CatMood.reactiveMoods,
      ),
    );
  }

  void toggleProfessionalMode() {
    _update(state.copyWith(professionalMode: !state.professionalMode));
  }

  void setProfessionalMode(bool enabled) {
    _update(state.copyWith(professionalMode: enabled));
  }

  void setProUnlocked(bool unlocked) {
    if (state.isPro == unlocked) return;
    _update(state.copyWith(isPro: unlocked));
    unawaited(
      ref
          .read(screenAwakeServiceProvider)
          .setKeepScreenOn(enabled: state.effectiveKeepScreenOn),
    );
  }

  void setKeySoundStyle(KeySoundStyle style) {
    _update(state.copyWith(keySoundStyle: style));
  }

  void setKeepScreenOn(bool enabled) {
    _update(state.copyWith(keepScreenOn: enabled));
    unawaited(
      ref
          .read(screenAwakeServiceProvider)
          .setKeepScreenOn(enabled: state.effectiveKeepScreenOn),
    );
  }

  void setAllowRotation(bool allowed) {
    _update(state.copyWith(allowRotation: allowed));
    unawaited(
      ref
          .read(screenOrientationServiceProvider)
          .setAllowRotation(allowed: allowed),
    );
  }

  void setSoundEnabled(bool enabled) {
    _update(state.copyWith(soundEnabled: enabled));
  }

  void setCatSoundEnabled(bool enabled) {
    _update(state.copyWith(catSoundEnabled: enabled));
  }

  void setHapticsEnabled(bool enabled) {
    _update(state.copyWith(hapticsEnabled: enabled));
  }

  void setDefaultAngleUnit(AngleUnit angleUnit) {
    _update(state.copyWith(defaultAngleUnit: angleUnit));
  }

  void setNumberGroupingStyle(NumberGroupingStyle style) {
    _update(state.copyWith(numberGroupingStyle: style));
  }

  void completeOnboarding() {
    if (state.onboardingCompleted) return;
    _update(state.copyWith(onboardingCompleted: true));
  }

  void completeFeatureTour() {
    if (state.featureTourCompleted) return;
    _update(state.copyWith(featureTourCompleted: true));
  }

  void resetFeatureTour() {
    _update(state.copyWith(featureTourCompleted: false));
  }

  void _update(AppSettings next) {
    state = next;
    unawaited(ref.read(settingsRepositoryProvider).save(next));
  }
}

final settingsControllerProvider =
    NotifierProvider<SettingsController, AppSettings>(SettingsController.new);
