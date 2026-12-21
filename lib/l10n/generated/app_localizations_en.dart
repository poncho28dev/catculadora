// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Catculadora';

  @override
  String get navCalculator => 'Calculator';

  @override
  String get navHistory => 'History';

  @override
  String get navSettings => 'Settings';

  @override
  String get historyTooltip => 'Calculation history';

  @override
  String get modeBasic => 'Basic';

  @override
  String get modeScientific => 'Scientific';

  @override
  String get switchToScientific => 'Switch to scientific mode';

  @override
  String get switchToBasic => 'Switch to basic mode';

  @override
  String copiedValue(String value) {
    return 'Copied: $value';
  }

  @override
  String semanticsError(String message) {
    return 'Error: $message';
  }

  @override
  String semanticsDisplayResult(String value) {
    return 'On-screen result: $value';
  }

  @override
  String get semanticsCopyHint => 'Long-press to copy result';

  @override
  String get semanticsMemoryActive => 'Memory active';

  @override
  String get semanticsProLocked => 'Requires Catculadora Pro';

  @override
  String get semanticsProUnlocked => 'Unlocked';

  @override
  String get historyReuseResultHint => 'Tap to reuse result';

  @override
  String get mathErrorDivisionByZero => 'Cannot divide by 0';

  @override
  String get mathErrorDomain => 'Outside mathematical domain';

  @override
  String get mathErrorOverflow => 'Number is too large';

  @override
  String get mathErrorUnbalancedParentheses => 'Unclosed parentheses';

  @override
  String get mathErrorSyntax => 'Incomplete expression';

  @override
  String get keyClearAll => 'Clear all';

  @override
  String get keyParenthesis => 'Parentheses';

  @override
  String get keyPercent => 'Percent';

  @override
  String get keyDivide => 'Divide';

  @override
  String get keyMultiply => 'Multiply';

  @override
  String get keySubtract => 'Subtract';

  @override
  String get keyAdd => 'Add';

  @override
  String get keyDecimal => 'Decimal point';

  @override
  String get keyBackspaceLabel => 'Delete';

  @override
  String get keyBackspaceSemantic => 'Delete last';

  @override
  String get keyEquals => 'Equals';

  @override
  String get keyMemoryClear => 'Clear memory';

  @override
  String get keyMemoryRecall => 'Recall memory';

  @override
  String get keyMemoryAdd => 'Add to memory';

  @override
  String get keyMemorySubtract => 'Subtract from memory';

  @override
  String get keyAngleDegToRad => 'Degrees mode, tap to switch to radians';

  @override
  String get keyAngleRadToDeg => 'Radians mode, tap to switch to degrees';

  @override
  String get keyOpenParen => 'Open parenthesis';

  @override
  String get keyCloseParen => 'Close parenthesis';

  @override
  String get keyPi => 'Pi';

  @override
  String get keyEuler => 'Euler\'s constant';

  @override
  String get keySin => 'Sine';

  @override
  String get keyCos => 'Cosine';

  @override
  String get keyTan => 'Tangent';

  @override
  String get keySqrt => 'Square root';

  @override
  String get keyLn => 'Natural logarithm';

  @override
  String get keyLog => 'Base-10 logarithm';

  @override
  String get keyPower => 'Power';

  @override
  String get keyFactorial => 'Factorial';

  @override
  String get keyInverseToggle => 'Inverse functions';

  @override
  String get keyAsin => 'Arcsine';

  @override
  String get keyAcos => 'Arccosine';

  @override
  String get keyAtan => 'Arctangent';

  @override
  String get keySquare => 'Squared';

  @override
  String get keyExpE => 'e to the power of x';

  @override
  String get keyPow10 => 'Ten to the power of x';

  @override
  String get historyTitle => 'History';

  @override
  String get historyClearTooltip => 'Clear history';

  @override
  String get historySearchHint => 'Search expression, result, or note...';

  @override
  String get historyClearSearchTooltip => 'Clear search';

  @override
  String get historyLoadError => 'Could not load local history.';

  @override
  String get historyLoadErrorShort => 'Could not load history';

  @override
  String get historyLoading => 'Loading history…';

  @override
  String get historyQuickEmpty => 'Your recent calculations will appear here';

  @override
  String get historyEmpty => 'No saved calculations yet';

  @override
  String historyNoMatches(String query) {
    return 'No matches for \"$query\"';
  }

  @override
  String get historyClearDialogTitle => 'Clear history';

  @override
  String get historyClearDialogContent =>
      'Are you sure you want to delete all saved calculations?';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get historyClearConfirm => 'Clear';

  @override
  String get historyReuseExpressionTooltip => 'Reuse full expression';

  @override
  String get historyDeleteEntryTooltip => 'Delete entry';

  @override
  String get catCoatBlackShort => 'Black';

  @override
  String get catCoatBlackName => 'Black cat';

  @override
  String get catCoatWhiteShort => 'White';

  @override
  String get catCoatWhiteName => 'White cat';

  @override
  String get catCoatOrangeShort => 'Orange';

  @override
  String get catCoatOrangeName => 'Orange cat';

  @override
  String get catCoatGrayShort => 'Gray';

  @override
  String get catCoatGrayName => 'Gray cat';

  @override
  String get catCoatSiameseShort => 'Siamese';

  @override
  String get catCoatSiameseName => 'Siamese cat';

  @override
  String get catCoatCalicoShort => 'Calico';

  @override
  String get catCoatCalicoName => 'Calico cat';

  @override
  String get catMoodHappy => 'Happy';

  @override
  String get catMoodHappyDesc =>
      'Default calm mood while calculating or when you return.';

  @override
  String get catMoodHappySemantic => 'happy';

  @override
  String get catMoodConfused => 'Confused';

  @override
  String get catMoodConfusedDesc =>
      'Shows up on math errors (division by zero or syntax).';

  @override
  String get catMoodConfusedSemantic => 'confused by a math error';

  @override
  String get catMoodSleepy => 'Sleepy';

  @override
  String get catMoodSleepyDesc =>
      'Falls asleep after 35 seconds of inactivity.';

  @override
  String get catMoodSleepySemantic => 'sleepy from inactivity';

  @override
  String get catMoodSurprised => 'Surprised';

  @override
  String get catMoodSurprisedDesc =>
      'Reacts when you get results of 1,000,000 or more.';

  @override
  String get catMoodSurprisedSemantic => 'surprised by a large result';

  @override
  String get catMoodPlayful => 'Playful';

  @override
  String get catMoodPlayfulDesc =>
      'Triggers whenever you tap or pet the cat on screen.';

  @override
  String get catMoodPlayfulSemantic => 'playful';

  @override
  String get catAvatarPetHint => 'Tap to pet the cat';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSectionConfig => 'Configuration';

  @override
  String get settingsSectionGuidesPrivacy => 'Guides & Privacy';

  @override
  String get settingsCatTitle => 'Cat & Coat';

  @override
  String get settingsCatHiddenSubtitle => 'Hidden • Professional Mode active';

  @override
  String get settingsAppearanceTitle => 'Appearance & Display';

  @override
  String settingsThemeSummary(String theme) {
    return '$theme theme';
  }

  @override
  String get settingsScreenAwakeTag => 'Screen awake';

  @override
  String get settingsPortraitOnlyTag => 'Portrait only';

  @override
  String get settingsAudioTitle => 'Sound & Haptics';

  @override
  String get settingsHapticsOn => 'Haptics on';

  @override
  String get settingsHapticsOff => 'No haptics';

  @override
  String get settingsSoundOn => 'Sounds on';

  @override
  String get settingsSoundOff => 'No sound';

  @override
  String get settingsCalculationTitle => 'Calculation & Format';

  @override
  String get settingsReplayOnboardingTitle => 'View welcome guide';

  @override
  String get settingsReplayOnboardingSubtitle =>
      'Revisit the initial Catculadora walkthrough';

  @override
  String get settingsReplayTourTitle => 'View feature tour';

  @override
  String get settingsReplayTourSubtitle =>
      'Highlight main features on the calculator again';

  @override
  String get settingsMemoryGuideTitle => 'Interactive memory guide';

  @override
  String get settingsMemoryGuideSubtitle =>
      'Learn by practicing how to use MC, MR, M+ and M−';

  @override
  String get settingsPrivacyTitle => 'Privacy policy';

  @override
  String get settingsPrivacySubtitle => 'Opens in your external browser';

  @override
  String get settingsPrivacyCopyFallback =>
      'Could not open browser. Link copied to clipboard.';

  @override
  String get settingsAboutTitle => 'Catculadora • Ad-Free & Offline';

  @override
  String get settingsAboutSubtitle =>
      'No ads, no subscriptions. 100% offline calculations with an optional one-time Pro upgrade.';

  @override
  String get catSettingsColorTitle => 'Your cat\'s coat';

  @override
  String get catSettingsHiddenStatus => 'Hidden (Professional Mode active)';

  @override
  String catSettingsSelectedStatus(String catName) {
    return '$catName selected';
  }

  @override
  String get catSettingsProModeTitle => 'Professional Mode';

  @override
  String get catSettingsProModeSubtitle =>
      'Hides the cat and kawaii accents for a clean, distraction-free look';

  @override
  String get catSettingsMoodsSectionTitle => 'Your cat\'s moods';

  @override
  String get catSettingsReactiveMoodsTitle => 'Reactive moods';

  @override
  String catSettingsReactiveAllOn(int count, int total) {
    return 'All active ($count of $total) • Turn them off together or one by one';
  }

  @override
  String get catSettingsReactiveAllOff =>
      'All off • Your cat stays in the Happy mood';

  @override
  String catSettingsReactivePartial(int count, int total) {
    return '$count of $total active';
  }

  @override
  String get catSettingsBaseBadge => 'Base';

  @override
  String get appearanceThemeTitle => 'App theme';

  @override
  String get appearanceThemeSubtitle =>
      'Choose light, dark, or follow your system theme and color palette';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get appearanceLanguageTitle => 'Language';

  @override
  String get appearanceLanguageSubtitle =>
      'Follow the system language or pick one manually';

  @override
  String get languageSystem => 'System';

  @override
  String get appearanceKeepScreenOnTitle => 'Keep screen awake';

  @override
  String get appearanceKeepScreenOnSubtitle =>
      'Prevents the screen from turning off while using the calculator';

  @override
  String get appearanceAllowRotationTitle => 'Allow screen rotation';

  @override
  String get appearanceAllowRotationSubtitle =>
      'Enable landscape rotation or turn off to lock in portrait';

  @override
  String get audioHapticsTitle => 'Haptic feedback';

  @override
  String get audioHapticsSubtitle =>
      'Gentle tactile vibration when tapping keys and controls';

  @override
  String get audioSoundTitle => 'Key sounds';

  @override
  String get audioSoundSubtitle =>
      'Soft offline key clicks without interrupting your music';

  @override
  String get audioCatSoundTitle => 'Cat sound';

  @override
  String get audioCatSoundSubtitle =>
      'Gentle cat sound when tapping or petting the cat';

  @override
  String get calcAngleUnitTitle => 'Default angle unit';

  @override
  String get calcAngleUnitSubtitle =>
      'Applied to trig functions (sin, cos, tan) on startup';

  @override
  String get calcAngleDegrees => 'Degrees (DEG)';

  @override
  String get calcAngleRadians => 'Radians (RAD)';

  @override
  String get calcNumberFormatTitle => 'Thousands & decimal separator';

  @override
  String get groupingCommaDotDesc => 'Comma thousands · dot decimal';

  @override
  String get groupingDotCommaDesc => 'Dot thousands · comma decimal';

  @override
  String get groupingSpaceDotDesc => 'Space thousands · dot decimal';

  @override
  String get groupingSpaceCommaDesc => 'Space thousands · comma decimal';

  @override
  String get groupingNoneDesc => 'No thousands separator';

  @override
  String get onboardingSkip => 'Skip';

  @override
  String get onboardingClose => 'Close';

  @override
  String get onboardingBack => 'Back';

  @override
  String get onboardingNext => 'Next';

  @override
  String get onboardingDone => 'Done';

  @override
  String get onboardingStart => 'Start calculating';

  @override
  String get onboardingStepWelcomeTitle => 'Welcome to Catculadora!';

  @override
  String get onboardingStepWelcomeSubtitle =>
      'Your exact, ad-free, 100% offline calculator with an interactive cat that reacts to your results.';

  @override
  String get onboardingStepFeaturesTitle =>
      'Precision and clarity in every step';

  @override
  String get onboardingStepFeaturesSubtitle =>
      'Switch between Basic and Scientific modes, use memory keys, and revisit calculations in local history.';

  @override
  String get onboardingStepPersonalizeTitle => 'Make it yours';

  @override
  String get onboardingStepPersonalizeSubtitle =>
      'Pick your favorite theme, sounds, or Professional Mode. Everything here is included and adjustable anytime in Settings.';

  @override
  String get onboardingPetHint => 'Tap the cat to say hi';

  @override
  String get onboardingBadgeOffline => '100% Offline';

  @override
  String get onboardingBadgeFree => 'Ad-free';

  @override
  String get onboardingPreviewModes => 'Basic • Scientific';

  @override
  String get onboardingPreviewNoteSample => 'Exact sample';

  @override
  String get onboardingCapScientificTitle => 'Scientific Mode';

  @override
  String get onboardingCapScientificDetail =>
      'Trigonometry, logarithms, powers, and factorials.';

  @override
  String get onboardingCapMemoryTitle => 'Quick memory';

  @override
  String get onboardingCapMemoryDetail =>
      'MC, MR, M+, and M− keys always within reach.';

  @override
  String get onboardingCapHistoryTitle => 'Searchable history';

  @override
  String get onboardingCapHistoryDetail =>
      'Saves calculations locally, lets you add notes, and finds them instantly.';

  @override
  String get onboardingChooseCat => 'Choose your cat';

  @override
  String get onboardingKeySoundsTitle => 'Key sounds';

  @override
  String get onboardingKeySoundsSubtitle => 'Soft 100% offline tones on tap';

  @override
  String tourQuickGuideProgress(int current, int total) {
    return 'Quick guide • $current of $total';
  }

  @override
  String get tourTryMemoryGuide => 'Try interactive guide';

  @override
  String get tourGotIt => 'Got it!';

  @override
  String get tourCatTitle => 'Your interactive cat';

  @override
  String get tourCatDesc =>
      'Tap anytime to pet it. It also reacts to big results, math errors, and idle time.';

  @override
  String get tourModeTitle => 'Basic & Scientific Mode';

  @override
  String get tourModeDesc =>
      'Tap here to switch instantly between the basic keypad and scientific functions (sin, cos, √, xʸ, !).';

  @override
  String get tourDisplayTitle => 'Live preview, copy & notes';

  @override
  String get tourDisplayDesc =>
      'See the exact preview as you type, long-press to copy the result, or tap the note icon after pressing = to label the calculation and search it in History.';

  @override
  String get tourMemoryTitle => 'Memory bar';

  @override
  String get tourMemoryDesc =>
      'Use M+ and M− to accumulate values, MR to recall the stored number, and MC to clear memory.';

  @override
  String get tourActionsTitle => 'History & Settings';

  @override
  String get tourActionsDesc =>
      'Open local History to search and reuse calculations, or go to Settings to customize theme, cat, sound, and number format.';

  @override
  String get memoryGuideTitle => 'Memory guide';

  @override
  String get memoryGuideModeGuide => 'Guide';

  @override
  String get memoryGuideModeFree => 'Free';

  @override
  String memoryGuideStepProgress(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get memoryGuideNextStep => 'Next step';

  @override
  String get memoryGuideSeeSummary => 'See summary';

  @override
  String get memoryGuideOnScreen => 'On screen';

  @override
  String get memoryGuideChooseNumber => 'Pick a number on screen';

  @override
  String get memoryGuideClearZero => 'Clear (0)';

  @override
  String get memoryGuideTapLabel => 'Tap';

  @override
  String get memoryGuideFreeIntro =>
      'Practice freely: pick a number on screen and tap M+, M−, MR, or MC.';

  @override
  String memoryGuideWrongKeyHint(
    String actionLabel,
    String actionTitle,
    String expectedLabel,
  ) {
    return 'That\'s $actionLabel ($actionTitle). For this step, try tapping $expectedLabel.';
  }

  @override
  String memoryGuideFreeAddFeedback(int screenValue, int memoryValue) {
    return 'M+ added $screenValue → Memory is now $memoryValue.';
  }

  @override
  String memoryGuideFreeSubFeedback(int screenValue, int memoryValue) {
    return 'M− subtracted $screenValue → Memory is now $memoryValue.';
  }

  @override
  String memoryGuideFreeRecallFeedback(int memoryValue) {
    return 'MR recalled $memoryValue onto the screen.';
  }

  @override
  String get memoryGuideFreeClearFeedback => 'MC cleared memory back to 0.';

  @override
  String get memoryGuideDoneTitle => 'You mastered memory!';

  @override
  String get memoryGuideDoneBody =>
      'Now you can accumulate subtotals, subtract discounts, and recall results anytime from the top keypad bar.';

  @override
  String get memoryGuideDoneBack => 'Back';

  @override
  String get memoryGuideDonePractice => 'Practice freely';

  @override
  String get memoryGuideDoneRestart => 'Repeat guide';

  @override
  String get memoryGuideCheatSheetTitle => 'Quick cheat sheet';

  @override
  String get memoryGuideCheatAdd =>
      'Adds the current on-screen value to memory.';

  @override
  String get memoryGuideCheatSub =>
      'Subtracts the current on-screen value from memory.';

  @override
  String get memoryGuideCheatRecall =>
      'Inserts the stored memory value into your calculation.';

  @override
  String get memoryGuideCheatClear => 'Clears memory and resets it to 0.';

  @override
  String get memoryGuideStep1Title => 'Store a value with M+';

  @override
  String get memoryGuideStep1Instruction =>
      'Imagine you have an expense of 100 on screen. Tap M+ to add and store it in memory.';

  @override
  String get memoryGuideStep1Feedback => 'Done! Memory now holds 100.';

  @override
  String get memoryGuideStep2Title => 'Accumulate another expense with M+';

  @override
  String get memoryGuideStep2Instruction =>
      'Now you calculated another expense of 25. Tap M+ again to add it without losing the previous 100 (100 + 25).';

  @override
  String get memoryGuideStep2Feedback =>
      'Great! Memory automatically accumulated 125.';

  @override
  String get memoryGuideStep3Title => 'Subtract a discount with M−';

  @override
  String get memoryGuideStep3Instruction =>
      'You got a discount of 15. Tap M− to subtract it directly from the stored total (125 − 15).';

  @override
  String get memoryGuideStep3Feedback => 'Exact! Memory is now 110.';

  @override
  String get memoryGuideStep4Title => 'Recall your total with MR';

  @override
  String get memoryGuideStep4Instruction =>
      'Even if you clear the screen (0), your total is safe. Tap MR to bring 110 back to the screen.';

  @override
  String get memoryGuideStep4Feedback =>
      'Perfect! MR brought 110 back to continue calculating.';

  @override
  String get memoryGuideStep5Title => 'Clear memory with MC';

  @override
  String get memoryGuideStep5Instruction =>
      'When you\'re done, tap MC to empty memory and reset it to 0.';

  @override
  String get memoryGuideStep5Feedback => 'Completed! Memory is back to 0.';

  @override
  String get proBadge => 'PRO';

  @override
  String get proScreenTitle => 'Catculadora Pro';

  @override
  String get proHeroSubtitle =>
      'Pay once, keep it forever. No ads, no subscriptions, and works 100% offline once unlocked.';

  @override
  String get proActiveBannerTitle => 'Catculadora Pro active!';

  @override
  String get proActiveBannerSubtitle =>
      'All Pro features are unlocked forever. Thank you for supporting the app!';

  @override
  String proBuyButtonWithPrice(String price) {
    return 'Unlock Pro • $price';
  }

  @override
  String get proBuyButtonDefault => 'Unlock Catculadora Pro (one-time)';

  @override
  String get proRestoreButton => 'Restore purchases';

  @override
  String get proOneTimeNote =>
      'One-time purchase via Google Play • No subscriptions or recurring fees.';

  @override
  String get proStoreUnavailable =>
      'Google Play is currently unavailable. Connect to the internet to buy or restore.';

  @override
  String get proProductNotFound =>
      'Catculadora Pro is not yet published in Google Play Console.';

  @override
  String get proPurchasePending =>
      'Your purchase is pending confirmation from Google Play.';

  @override
  String get proPurchaseCancelled => 'Purchase cancelled.';

  @override
  String get proPurchaseError =>
      'Could not complete purchase. Please try again.';

  @override
  String get proPurchaseUnlocked => 'Done! Catculadora Pro is unlocked.';

  @override
  String get proNothingToRestore =>
      'No previous Catculadora Pro purchases were found for this Google Play account.';

  @override
  String get proVerificationFailed =>
      'We couldn\'t verify your purchase with Google Play. Please check your account and try again.';

  @override
  String get proFeatureCoatsTitle => '5 extra cat coats';

  @override
  String get proFeatureCoatsDesc =>
      'Unlock White, Orange, Gray, Siamese, and Calico in addition to the Black cat.';

  @override
  String get proFeatureMoodsTitle => 'Cat mood controls';

  @override
  String get proFeatureMoodsDesc =>
      'Turn reactive moods on or off individually or all together.';

  @override
  String get proFeatureSoundsTitle => 'Customizable key sounds';

  @override
  String get proFeatureSoundsDesc =>
      'Switch key sounds between Classic, Soft, Mechanical, and Marimba.';

  @override
  String get proFeatureFormattingTitle => '5 number format styles';

  @override
  String get proFeatureFormattingDesc =>
      'Customize thousands and decimal separators (1,234.56, 1.234,56, 1 234.56 & more).';

  @override
  String get proFeatureScreenAwakeTitle => 'Keep screen awake';

  @override
  String get proFeatureScreenAwakeDesc =>
      'Prevents the screen from turning off during long calculation sessions.';

  @override
  String get settingsProCardTitle => 'Catculadora Pro';

  @override
  String get settingsProCardActiveSubtitle =>
      'Unlocked • All Pro features active';

  @override
  String get settingsProCardLockedSubtitle =>
      'One-time unlock • 5 extra coats, key sounds, moods, formats & awake screen';

  @override
  String get audioKeySoundStyleTitle => 'Key sound style';

  @override
  String get audioKeySoundStyleSubtitle =>
      'Pick a 100% offline key click style (Classic free; extra styles in Pro)';

  @override
  String get keySoundClassic => 'Classic';

  @override
  String get keySoundSoft => 'Soft';

  @override
  String get keySoundMechanical => 'Mechanical';

  @override
  String get keySoundMarimba => 'Marimba';

  @override
  String proPreviewCatTitle(String coat) {
    return 'Preview: $coat';
  }

  @override
  String proPreviewSoundTitle(String style) {
    return 'Sound preview: $style';
  }

  @override
  String get proPreviewFormatTitle => 'Format preview';

  @override
  String get proPreviewUnlockButton => 'Unlock with Pro';

  @override
  String get noteAddTooltip => 'Add note';

  @override
  String get noteEditTooltip => 'Edit note';

  @override
  String get noteDialogAddTitle => 'Add note';

  @override
  String get noteDialogEditTitle => 'Edit note';

  @override
  String get noteFieldHint => 'e.g. Rent, groceries, discount...';

  @override
  String get noteSaveError => 'Could not save the note.';

  @override
  String get noteSaveButton => 'Save';

  @override
  String get noteRemoveButton => 'Remove';
}
