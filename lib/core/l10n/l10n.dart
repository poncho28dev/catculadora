import 'package:flutter/widgets.dart';

import '../../features/cat_companion/domain/entities/cat_mood.dart';
import '../../features/onboarding/domain/entities/feature_tour_step.dart';
import '../../features/onboarding/domain/entities/memory_guide_step.dart';
import '../../features/onboarding/domain/entities/onboarding_step.dart';
import '../../features/settings/domain/entities/app_language_preference.dart';
import '../../features/settings/domain/entities/number_grouping_style.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../l10n/generated/app_localizations_es.dart';
import '../math_engine/models/math_error.dart';
import '../platform/key_sound_style.dart';
import '../theme/app_theme_preference.dart';
import '../theme/cat_appearance.dart';

export '../../l10n/generated/app_localizations.dart';

/// Acceso seguro a [AppLocalizations] con respaldo inmediato en español cuando
/// un widget se monta en pruebas aisladas sin `localizationsDelegates`.
extension AppLocalizationsContext on BuildContext {
  AppLocalizations get l10n =>
      AppLocalizations.of(this) ?? AppLocalizationsEs();
}

/// Resuelve etiquetas traducidas para entidades de dominio Dart puras sin
/// introducir dependencias de Flutter en las capas `domain/`.
extension AppLocalizationsDomain on AppLocalizations {
  String catCoatShort(CatAppearance appearance) => switch (appearance) {
    CatAppearance.blackCat => catCoatBlackShort,
    CatAppearance.whiteCat => catCoatWhiteShort,
    CatAppearance.orangeCat => catCoatOrangeShort,
    CatAppearance.grayCat => catCoatGrayShort,
    CatAppearance.siameseCat => catCoatSiameseShort,
    CatAppearance.calicoCat => catCoatCalicoShort,
  };

  String catCoatName(CatAppearance appearance) => switch (appearance) {
    CatAppearance.blackCat => catCoatBlackName,
    CatAppearance.whiteCat => catCoatWhiteName,
    CatAppearance.orangeCat => catCoatOrangeName,
    CatAppearance.grayCat => catCoatGrayName,
    CatAppearance.siameseCat => catCoatSiameseName,
    CatAppearance.calicoCat => catCoatCalicoName,
  };

  String catMoodTitle(CatMood mood) => switch (mood) {
    CatMood.happy => catMoodHappy,
    CatMood.confused => catMoodConfused,
    CatMood.sleepy => catMoodSleepy,
    CatMood.surprised => catMoodSurprised,
    CatMood.playful => catMoodPlayful,
  };

  String catMoodDescription(CatMood mood) => switch (mood) {
    CatMood.happy => catMoodHappyDesc,
    CatMood.confused => catMoodConfusedDesc,
    CatMood.sleepy => catMoodSleepyDesc,
    CatMood.surprised => catMoodSurprisedDesc,
    CatMood.playful => catMoodPlayfulDesc,
  };

  String catMoodSemantic(CatMood mood) => switch (mood) {
    CatMood.happy => catMoodHappySemantic,
    CatMood.confused => catMoodConfusedSemantic,
    CatMood.sleepy => catMoodSleepySemantic,
    CatMood.surprised => catMoodSurprisedSemantic,
    CatMood.playful => catMoodPlayfulSemantic,
  };

  String themeLabel(AppThemePreference preference) => switch (preference) {
    AppThemePreference.system => themeSystem,
    AppThemePreference.light => themeLight,
    AppThemePreference.dark => themeDark,
  };

  String languageLabel(AppLanguagePreference preference) =>
      preference == AppLanguagePreference.system
      ? languageSystem
      : preference.nativeLabel;

  String keySoundLabel(KeySoundStyle style) => switch (style) {
    KeySoundStyle.classic => keySoundClassic,
    KeySoundStyle.soft => keySoundSoft,
    KeySoundStyle.mechanical => keySoundMechanical,
    KeySoundStyle.marimba => keySoundMarimba,
  };

  String groupingDescription(NumberGroupingStyle style) => switch (style) {
    NumberGroupingStyle.commaDot => groupingCommaDotDesc,
    NumberGroupingStyle.dotComma => groupingDotCommaDesc,
    NumberGroupingStyle.spaceDot => groupingSpaceDotDesc,
    NumberGroupingStyle.spaceComma => groupingSpaceCommaDesc,
    NumberGroupingStyle.none => groupingNoneDesc,
  };

  String mathErrorMessage(MathErrorType type) => switch (type) {
    MathErrorType.divisionByZero => mathErrorDivisionByZero,
    MathErrorType.domainError => mathErrorDomain,
    MathErrorType.overflow => mathErrorOverflow,
    MathErrorType.unbalancedParentheses => mathErrorUnbalancedParentheses,
    MathErrorType.syntaxError => mathErrorSyntax,
    MathErrorType.emptyExpression => '',
  };

  String onboardingStepTitle(OnboardingStep step) => switch (step) {
    OnboardingStep.welcome => onboardingStepWelcomeTitle,
    OnboardingStep.features => onboardingStepFeaturesTitle,
    OnboardingStep.personalize => onboardingStepPersonalizeTitle,
  };

  String onboardingStepSubtitle(OnboardingStep step) => switch (step) {
    OnboardingStep.welcome => onboardingStepWelcomeSubtitle,
    OnboardingStep.features => onboardingStepFeaturesSubtitle,
    OnboardingStep.personalize => onboardingStepPersonalizeSubtitle,
  };

  String tourTargetTitle(FeatureTourTarget target) => switch (target) {
    FeatureTourTarget.catCompanion => tourCatTitle,
    FeatureTourTarget.modeToggle => tourModeTitle,
    FeatureTourTarget.displayPanel => tourDisplayTitle,
    FeatureTourTarget.memoryBar => tourMemoryTitle,
    FeatureTourTarget.headerActions => tourActionsTitle,
  };

  String tourTargetDescription(FeatureTourTarget target) => switch (target) {
    FeatureTourTarget.catCompanion => tourCatDesc,
    FeatureTourTarget.modeToggle => tourModeDesc,
    FeatureTourTarget.displayPanel => tourDisplayDesc,
    FeatureTourTarget.memoryBar => tourMemoryDesc,
    FeatureTourTarget.headerActions => tourActionsDesc,
  };

  String memoryActionShortTitle(MemoryKeyAction action) => switch (action) {
    MemoryKeyAction.memoryClear => keyMemoryClear,
    MemoryKeyAction.memoryRecall => keyMemoryRecall,
    MemoryKeyAction.memoryAdd => keyMemoryAdd,
    MemoryKeyAction.memorySubtract => keyMemorySubtract,
  };

  String memoryGuideStepTitle(int stepIndex) => switch (stepIndex) {
    0 => memoryGuideStep1Title,
    1 => memoryGuideStep2Title,
    2 => memoryGuideStep3Title,
    3 => memoryGuideStep4Title,
    _ => memoryGuideStep5Title,
  };

  String memoryGuideStepInstruction(int stepIndex) => switch (stepIndex) {
    0 => memoryGuideStep1Instruction,
    1 => memoryGuideStep2Instruction,
    2 => memoryGuideStep3Instruction,
    3 => memoryGuideStep4Instruction,
    _ => memoryGuideStep5Instruction,
  };

  String memoryGuideStepFeedback(int stepIndex) => switch (stepIndex) {
    0 => memoryGuideStep1Feedback,
    1 => memoryGuideStep2Feedback,
    2 => memoryGuideStep3Feedback,
    3 => memoryGuideStep4Feedback,
    _ => memoryGuideStep5Feedback,
  };
}
