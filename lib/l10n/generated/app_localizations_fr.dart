// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Catculadora';

  @override
  String get navCalculator => 'Calculatrice';

  @override
  String get navHistory => 'Historique';

  @override
  String get navSettings => 'Paramètres';

  @override
  String get historyTooltip => 'Historique des calculs';

  @override
  String get modeBasic => 'Basique';

  @override
  String get modeScientific => 'Scientifique';

  @override
  String get switchToScientific => 'Passer en mode scientifique';

  @override
  String get switchToBasic => 'Passer en mode basique';

  @override
  String copiedValue(String value) {
    return 'Copié : $value';
  }

  @override
  String semanticsError(String message) {
    return 'Erreur : $message';
  }

  @override
  String semanticsDisplayResult(String value) {
    return 'Résultat affiché : $value';
  }

  @override
  String get semanticsCopyHint => 'Appui long pour copier le résultat';

  @override
  String get semanticsMemoryActive => 'Mémoire active';

  @override
  String get semanticsProLocked => 'Nécessite Catculadora Pro';

  @override
  String get semanticsProUnlocked => 'Débloqué';

  @override
  String get historyReuseResultHint => 'Appuyez pour réutiliser le résultat';

  @override
  String get mathErrorDivisionByZero => 'Division par 0 impossible';

  @override
  String get mathErrorDomain => 'Hors domaine mathématique';

  @override
  String get mathErrorOverflow => 'Nombre trop grand';

  @override
  String get mathErrorUnbalancedParentheses => 'Parenthèses non fermées';

  @override
  String get mathErrorSyntax => 'Expression incomplète';

  @override
  String get keyClearAll => 'Tout effacer';

  @override
  String get keyParenthesis => 'Parenthèses';

  @override
  String get keyPercent => 'Pourcentage';

  @override
  String get keyDivide => 'Diviser';

  @override
  String get keyMultiply => 'Multiplier';

  @override
  String get keySubtract => 'Soustraire';

  @override
  String get keyAdd => 'Additionner';

  @override
  String get keyDecimal => 'Point décimal';

  @override
  String get keyBackspaceLabel => 'Effacer';

  @override
  String get keyBackspaceSemantic => 'Effacer le dernier';

  @override
  String get keyEquals => 'Égal';

  @override
  String get keyMemoryClear => 'Effacer la mémoire';

  @override
  String get keyMemoryRecall => 'Rappeler la mémoire';

  @override
  String get keyMemoryAdd => 'Ajouter à la mémoire';

  @override
  String get keyMemorySubtract => 'Soustraire de la mémoire';

  @override
  String get keyAngleDegToRad => 'Mode degrés, toucher pour passer en radians';

  @override
  String get keyAngleRadToDeg => 'Mode radians, toucher pour passer en degrés';

  @override
  String get keyOpenParen => 'Ouvrir parenthèse';

  @override
  String get keyCloseParen => 'Fermer parenthèse';

  @override
  String get keyPi => 'Pi';

  @override
  String get keyEuler => 'Constante d\'Euler';

  @override
  String get keySin => 'Sinus';

  @override
  String get keyCos => 'Cosinus';

  @override
  String get keyTan => 'Tangente';

  @override
  String get keySqrt => 'Racine carrée';

  @override
  String get keyLn => 'Logarithme népérien';

  @override
  String get keyLog => 'Logarithme décimal';

  @override
  String get keyPower => 'Puissance';

  @override
  String get keyFactorial => 'Factorielle';

  @override
  String get keyInverseToggle => 'Fonctions inverses';

  @override
  String get keyAsin => 'Arc sinus';

  @override
  String get keyAcos => 'Arc cosinus';

  @override
  String get keyAtan => 'Arc tangente';

  @override
  String get keySquare => 'Au carré';

  @override
  String get keyExpE => 'Exponentielle base e';

  @override
  String get keyPow10 => 'Dix puissance x';

  @override
  String get historyTitle => 'Historique';

  @override
  String get historyClearTooltip => 'Vider l\'historique';

  @override
  String get historySearchHint =>
      'Rechercher une expression, un résultat ou une note...';

  @override
  String get historyClearSearchTooltip => 'Effacer la recherche';

  @override
  String get historyLoadError => 'Impossible de charger l\'historique local.';

  @override
  String get historyLoadErrorShort => 'Impossible de charger l\'historique';

  @override
  String get historyLoading => 'Chargement de l\'historique…';

  @override
  String get historyQuickEmpty => 'Vos calculs récents apparaîtront ici';

  @override
  String get historyEmpty => 'Aucun calcul enregistré';

  @override
  String historyNoMatches(String query) {
    return 'Aucun résultat pour « $query »';
  }

  @override
  String get historyClearDialogTitle => 'Vider l\'historique';

  @override
  String get historyClearDialogContent =>
      'Voulez-vous vraiment supprimer tous les calculs enregistrés ?';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get historyClearConfirm => 'Vider';

  @override
  String get historyReuseExpressionTooltip =>
      'Réutiliser l\'expression complète';

  @override
  String get historyDeleteEntryTooltip => 'Supprimer l\'entrée';

  @override
  String get catCoatBlackShort => 'Noir';

  @override
  String get catCoatBlackName => 'Chat noir';

  @override
  String get catCoatWhiteShort => 'Blanc';

  @override
  String get catCoatWhiteName => 'Chat blanc';

  @override
  String get catCoatOrangeShort => 'Roux';

  @override
  String get catCoatOrangeName => 'Chat roux';

  @override
  String get catCoatGrayShort => 'Gris';

  @override
  String get catCoatGrayName => 'Chat gris';

  @override
  String get catCoatSiameseShort => 'Siamois';

  @override
  String get catCoatSiameseName => 'Chat siamois';

  @override
  String get catCoatCalicoShort => 'Calico';

  @override
  String get catCoatCalicoName => 'Chat calico';

  @override
  String get catMoodHappy => 'Content';

  @override
  String get catMoodHappyDesc =>
      'Humeur calme par défaut lors des calculs ou à votre retour.';

  @override
  String get catMoodHappySemantic => 'content';

  @override
  String get catMoodConfused => 'Confus';

  @override
  String get catMoodConfusedDesc =>
      'Apparaît en cas d\'erreur mathématique (division par zéro ou syntaxe).';

  @override
  String get catMoodConfusedSemantic =>
      'confus suite à une erreur mathématique';

  @override
  String get catMoodSleepy => 'Endormi';

  @override
  String get catMoodSleepyDesc => 'S\'endort après 35 secondes d\'inactivité.';

  @override
  String get catMoodSleepySemantic => 'endormi par inactivité';

  @override
  String get catMoodSurprised => 'Surpris';

  @override
  String get catMoodSurprisedDesc =>
      'Réagit lorsque le résultat atteint 1 000 000 ou plus.';

  @override
  String get catMoodSurprisedSemantic => 'surpris par un grand résultat';

  @override
  String get catMoodPlayful => 'Joueur';

  @override
  String get catMoodPlayfulDesc =>
      'S\'active quand vous touchez ou caressez le chat à l\'écran.';

  @override
  String get catMoodPlayfulSemantic => 'joueur';

  @override
  String get catAvatarPetHint => 'Touchez pour caresser le chat';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get settingsSectionConfig => 'Configuration';

  @override
  String get settingsSectionGuidesPrivacy => 'Guides et Confidentialité';

  @override
  String get settingsCatTitle => 'Mascotte et Couleur';

  @override
  String get settingsCatHiddenSubtitle => 'Masquée • Mode Professionnel actif';

  @override
  String get settingsAppearanceTitle => 'Apparence et Écran';

  @override
  String settingsThemeSummary(String theme) {
    return 'Thème $theme';
  }

  @override
  String get settingsScreenAwakeTag => 'Écran allumé';

  @override
  String get settingsPortraitOnlyTag => 'Portrait uniquement';

  @override
  String get settingsAudioTitle => 'Son et Vibrations';

  @override
  String get settingsHapticsOn => 'Vibrations actives';

  @override
  String get settingsHapticsOff => 'Sans vibrations';

  @override
  String get settingsSoundOn => 'Sons actifs';

  @override
  String get settingsSoundOff => 'Sans son';

  @override
  String get settingsCalculationTitle => 'Calcul et Format';

  @override
  String get settingsReplayOnboardingTitle => 'Revoir le guide de bienvenue';

  @override
  String get settingsReplayOnboardingSubtitle =>
      'Parcourez de nouveau la présentation de Catculadora';

  @override
  String get settingsReplayTourTitle => 'Revoir la visite guidée';

  @override
  String get settingsReplayTourSubtitle =>
      'Affiche à nouveau les fonctions principales sur la calculatrice';

  @override
  String get settingsMemoryGuideTitle => 'Guide interactif de mémoire';

  @override
  String get settingsMemoryGuideSubtitle =>
      'Apprenez par la pratique à utiliser MC, MR, M+ et M−';

  @override
  String get settingsPrivacyTitle => 'Politique de confidentialité';

  @override
  String get settingsPrivacySubtitle => 'S\'ouvre dans le navigateur externe';

  @override
  String get settingsPrivacyCopyFallback =>
      'Impossible d\'ouvrir le navigateur. Lien copié.';

  @override
  String get settingsAboutTitle => 'Catculadora • Sans pub et Hors ligne';

  @override
  String get settingsAboutSubtitle =>
      'Sans publicité ni abonnement. Calculs 100 % hors ligne avec option Pro en paiement unique.';

  @override
  String get catSettingsColorTitle => 'Couleur de votre chat';

  @override
  String get catSettingsHiddenStatus => 'Masquée (Mode Professionnel actif)';

  @override
  String catSettingsSelectedStatus(String catName) {
    return '$catName sélectionné';
  }

  @override
  String get catSettingsProModeTitle => 'Mode Professionnel';

  @override
  String get catSettingsProModeSubtitle =>
      'Masque le chat et les touches kawaii pour une interface totalement sobre';

  @override
  String get catSettingsMoodsSectionTitle => 'Humeurs de votre chat';

  @override
  String get catSettingsReactiveMoodsTitle => 'Humeurs réactives';

  @override
  String catSettingsReactiveAllOn(int count, int total) {
    return 'Toutes actives ($count sur $total) • Désactivez ensemble ou une par une';
  }

  @override
  String get catSettingsReactiveAllOff =>
      'Toutes désactivées • Le chat reste en humeur Content';

  @override
  String catSettingsReactivePartial(int count, int total) {
    return '$count sur $total actives';
  }

  @override
  String get catSettingsBaseBadge => 'Base';

  @override
  String get appearanceThemeTitle => 'Thème de l\'application';

  @override
  String get appearanceThemeSubtitle =>
      'Choisissez clair, sombre ou suivez le thème et la palette du système';

  @override
  String get themeSystem => 'Système';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get appearanceLanguageTitle => 'Langue';

  @override
  String get appearanceLanguageSubtitle =>
      'Suivez la langue du système ou choisissez-en une manuellement';

  @override
  String get languageSystem => 'Système';

  @override
  String get appearanceKeepScreenOnTitle => 'Garder l\'écran allumé';

  @override
  String get appearanceKeepScreenOnSubtitle =>
      'Empêche la mise en veille de l\'écran pendant vos calculs';

  @override
  String get appearanceAllowRotationTitle =>
      'Autoriser la rotation de l\'écran';

  @override
  String get appearanceAllowRotationSubtitle =>
      'Activez le mode paysage ou désactivez pour verrouiller en portrait';

  @override
  String get audioHapticsTitle => 'Retour haptique';

  @override
  String get audioHapticsSubtitle =>
      'Légère vibration tactile à chaque pression sur les touches';

  @override
  String get audioSoundTitle => 'Sons des touches';

  @override
  String get audioSoundSubtitle =>
      'Effets doux sur chaque touche sans couper votre musique';

  @override
  String get audioCatSoundTitle => 'Son du chat';

  @override
  String get audioCatSoundSubtitle =>
      'Petit son doux lorsque vous touchez ou caressez le chat';

  @override
  String get calcAngleUnitTitle => 'Unité d\'angle par défaut';

  @override
  String get calcAngleUnitSubtitle =>
      'Appliquée aux fonctions trigonométriques (sin, cos, tan) au démarrage';

  @override
  String get calcAngleDegrees => 'Degrés (DEG)';

  @override
  String get calcAngleRadians => 'Radians (RAD)';

  @override
  String get calcNumberFormatTitle => 'Séparateur de milliers et décimal';

  @override
  String get groupingCommaDotDesc => 'Virgule milliers · point décimal';

  @override
  String get groupingDotCommaDesc => 'Point milliers · virgule décimale';

  @override
  String get groupingSpaceDotDesc => 'Espace milliers · point décimal';

  @override
  String get groupingSpaceCommaDesc => 'Espace milliers · virgule décimale';

  @override
  String get groupingNoneDesc => 'Sans séparateur de milliers';

  @override
  String get onboardingSkip => 'Passer';

  @override
  String get onboardingClose => 'Fermer';

  @override
  String get onboardingBack => 'Retour';

  @override
  String get onboardingNext => 'Suivant';

  @override
  String get onboardingDone => 'Terminé';

  @override
  String get onboardingStart => 'Commencer à calculer';

  @override
  String get onboardingStepWelcomeTitle => 'Bienvenue sur Catculadora !';

  @override
  String get onboardingStepWelcomeSubtitle =>
      'Votre calculatrice exacte, sans publicité et 100 % hors ligne, accompagnée d\'un chat interactif qui réagit à vos résultats.';

  @override
  String get onboardingStepFeaturesTitle =>
      'Précision et clarté à chaque calcul';

  @override
  String get onboardingStepFeaturesSubtitle =>
      'Alternez entre mode Basique et Scientifique, utilisez la mémoire et retrouvez vos calculs dans l\'historique local.';

  @override
  String get onboardingStepPersonalizeTitle => 'À votre image';

  @override
  String get onboardingStepPersonalizeSubtitle =>
      'Réglez votre thème favori, les sons ou le Mode Professionnel. Tout est inclus et modifiable dans les Paramètres.';

  @override
  String get onboardingPetHint => 'Touchez le chat pour lui dire bonjour';

  @override
  String get onboardingBadgeOffline => '100 % Hors ligne';

  @override
  String get onboardingBadgeFree => 'Sans pub';

  @override
  String get onboardingPreviewModes => 'Basique • Scientifique';

  @override
  String get onboardingPreviewNoteSample => 'Exemple exact';

  @override
  String get onboardingCapScientificTitle => 'Mode Scientifique';

  @override
  String get onboardingCapScientificDetail =>
      'Trigonométrie, logarithmes, puissances et factorielles.';

  @override
  String get onboardingCapMemoryTitle => 'Mémoire rapide';

  @override
  String get onboardingCapMemoryDetail =>
      'Touches MC, MR, M+ et M− toujours accessibles.';

  @override
  String get onboardingCapHistoryTitle => 'Historique avec recherche';

  @override
  String get onboardingCapHistoryDetail =>
      'Enregistre vos calculs en local, ajoutez des notes et retrouvez-les vite.';

  @override
  String get onboardingChooseCat => 'Choisissez votre chat';

  @override
  String get onboardingKeySoundsTitle => 'Sons des touches';

  @override
  String get onboardingKeySoundsSubtitle =>
      'Tons doux 100 % hors ligne au toucher';

  @override
  String tourQuickGuideProgress(int current, int total) {
    return 'Guide rapide • $current sur $total';
  }

  @override
  String get tourTryMemoryGuide => 'Essayer le guide interactif';

  @override
  String get tourGotIt => 'Compris !';

  @override
  String get tourCatTitle => 'Votre chat interactif';

  @override
  String get tourCatDesc =>
      'Touchez-le à tout moment pour le caresser. Il réagit aussi aux grands résultats, erreurs et pauses.';

  @override
  String get tourModeTitle => 'Mode Basique et Scientifique';

  @override
  String get tourModeDesc =>
      'Touchez ici pour basculer entre le clavier basique et les fonctions scientifiques (sin, cos, √, xʸ, !).';

  @override
  String get tourDisplayTitle => 'Aperçu, copie et notes';

  @override
  String get tourDisplayDesc =>
      'Voyez l\'aperçu en direct, appuyez longuement pour copier le résultat ou touchez l\'icône de note après = pour étiqueter le calcul et le chercher dans l\'Historique.';

  @override
  String get tourMemoryTitle => 'Barre de mémoire';

  @override
  String get tourMemoryDesc =>
      'Utilisez M+ et M− pour cumuler des valeurs, MR pour rappeler le nombre enregistré et MC pour vider la mémoire.';

  @override
  String get tourActionsTitle => 'Historique et Paramètres';

  @override
  String get tourActionsDesc =>
      'Ouvrez l\'Historique local pour chercher et réutiliser vos calculs, ou les Paramètres pour personnaliser thème, chat, son et format.';

  @override
  String get memoryGuideTitle => 'Guide de mémoire';

  @override
  String get memoryGuideModeGuide => 'Guide';

  @override
  String get memoryGuideModeFree => 'Libre';

  @override
  String memoryGuideStepProgress(int current, int total) {
    return 'Étape $current sur $total';
  }

  @override
  String get memoryGuideNextStep => 'Étape suivante';

  @override
  String get memoryGuideSeeSummary => 'Voir le résumé';

  @override
  String get memoryGuideOnScreen => 'À l\'écran';

  @override
  String get memoryGuideChooseNumber => 'Choisissez un nombre à l\'écran';

  @override
  String get memoryGuideClearZero => 'Effacer (0)';

  @override
  String get memoryGuideTapLabel => 'Toucher';

  @override
  String get memoryGuideFreeIntro =>
      'Pratiquez librement : changez le nombre affiché puis touchez M+, M−, MR ou MC.';

  @override
  String memoryGuideWrongKeyHint(
    String actionLabel,
    String actionTitle,
    String expectedLabel,
  ) {
    return 'C\'est $actionLabel ($actionTitle). Pour cette étape, essayez de toucher $expectedLabel.';
  }

  @override
  String memoryGuideFreeAddFeedback(int screenValue, int memoryValue) {
    return 'M+ a ajouté $screenValue → La mémoire vaut maintenant $memoryValue.';
  }

  @override
  String memoryGuideFreeSubFeedback(int screenValue, int memoryValue) {
    return 'M− a soustrait $screenValue → La mémoire vaut maintenant $memoryValue.';
  }

  @override
  String memoryGuideFreeRecallFeedback(int memoryValue) {
    return 'MR a rappelé $memoryValue à l\'écran.';
  }

  @override
  String get memoryGuideFreeClearFeedback => 'MC a remis la mémoire à 0.';

  @override
  String get memoryGuideDoneTitle => 'Vous maîtrisez la mémoire !';

  @override
  String get memoryGuideDoneBody =>
      'Vous pouvez désormais cumuler des sous-totaux, soustraire des remises et rappeler des résultats à tout moment depuis la barre du clavier.';

  @override
  String get memoryGuideDoneBack => 'Retour';

  @override
  String get memoryGuideDonePractice => 'Pratiquer librement';

  @override
  String get memoryGuideDoneRestart => 'Refaire le guide';

  @override
  String get memoryGuideCheatSheetTitle => 'Mémo rapide';

  @override
  String get memoryGuideCheatAdd => 'Ajoute la valeur affichée à la mémoire.';

  @override
  String get memoryGuideCheatSub =>
      'Soustrait la valeur affichée de la mémoire.';

  @override
  String get memoryGuideCheatRecall =>
      'Insère la valeur en mémoire dans votre calcul.';

  @override
  String get memoryGuideCheatClear => 'Efface la mémoire et la remet à 0.';

  @override
  String get memoryGuideStep1Title => 'Enregistrez une valeur avec M+';

  @override
  String get memoryGuideStep1Instruction =>
      'Imaginez une dépense de 100 à l\'écran. Touchez M+ pour l\'ajouter et la mémoriser.';

  @override
  String get memoryGuideStep1Feedback =>
      'C\'est fait ! La mémoire contient maintenant 100.';

  @override
  String get memoryGuideStep2Title => 'Cumulez une autre dépense avec M+';

  @override
  String get memoryGuideStep2Instruction =>
      'Vous avez une autre dépense de 25. Touchez encore M+ pour l\'ajouter sans perdre les 100 précédents (100 + 25).';

  @override
  String get memoryGuideStep2Feedback =>
      'Super ! La mémoire a cumulé 125 automatiquement.';

  @override
  String get memoryGuideStep3Title => 'Soustrayez une remise avec M−';

  @override
  String get memoryGuideStep3Instruction =>
      'Vous obtenez une remise de 15. Touchez M− pour la déduire directement du total enregistré (125 − 15).';

  @override
  String get memoryGuideStep3Feedback => 'Exact ! La mémoire passe à 110.';

  @override
  String get memoryGuideStep4Title => 'Rappelez votre total avec MR';

  @override
  String get memoryGuideStep4Instruction =>
      'Même si vous effacez l\'écran (0), votre total reste sauvegardé. Touchez MR pour ramener 110 à l\'écran.';

  @override
  String get memoryGuideStep4Feedback =>
      'Parfait ! MR a affiché 110 pour poursuivre le calcul.';

  @override
  String get memoryGuideStep5Title => 'Videz la mémoire avec MC';

  @override
  String get memoryGuideStep5Instruction =>
      'Une fois terminé, touchez MC pour vider la mémoire et la remettre à 0.';

  @override
  String get memoryGuideStep5Feedback =>
      'Terminé ! La mémoire est revenue à 0.';

  @override
  String get proBadge => 'PRO';

  @override
  String get proScreenTitle => 'Catculadora Pro';

  @override
  String get proHeroSubtitle =>
      'Un paiement unique à vie. Sans pub, sans abonnement et 100 % hors ligne une fois débloqué.';

  @override
  String get proActiveBannerTitle => 'Catculadora Pro actif !';

  @override
  String get proActiveBannerSubtitle =>
      'Toutes les fonctions Pro sont débloquées à vie. Merci pour votre soutien !';

  @override
  String proBuyButtonWithPrice(String price) {
    return 'Débloquer Pro • $price';
  }

  @override
  String get proBuyButtonDefault =>
      'Débloquer Catculadora Pro (paiement unique)';

  @override
  String get proRestoreButton => 'Restaurer les achats';

  @override
  String get proOneTimeNote =>
      'Paiement unique via Google Play • Sans abonnement ni frais récurrents.';

  @override
  String get proStoreUnavailable =>
      'Google Play est indisponible pour le moment. Connectez-vous pour acheter ou restaurer.';

  @override
  String get proProductNotFound =>
      'Le produit Catculadora Pro n\'est pas encore publié sur Google Play Console.';

  @override
  String get proPurchasePending =>
      'Votre achat est en attente de confirmation Google Play.';

  @override
  String get proPurchaseCancelled => 'Achat annulé.';

  @override
  String get proPurchaseError =>
      'Impossible de finaliser l\'achat. Veuillez réessayer.';

  @override
  String get proPurchaseUnlocked =>
      'C\'est fait ! Catculadora Pro est débloqué.';

  @override
  String get proNothingToRestore =>
      'Aucun achat précédent de Catculadora Pro n\'a été trouvé pour ce compte Google Play.';

  @override
  String get proVerificationFailed =>
      'Impossible de vérifier votre achat auprès de Google Play. Vérifiez votre compte et réessayez.';

  @override
  String get proFeatureCoatsTitle => '5 pelages de chat supplémentaires';

  @override
  String get proFeatureCoatsDesc =>
      'Débloquez Blanc, Roux, Gris, Siamois et Calico en plus du Chat noir.';

  @override
  String get proFeatureMoodsTitle => 'Contrôle des humeurs du chat';

  @override
  String get proFeatureMoodsDesc =>
      'Activez ou désactivez chaque humeur réactive séparément ou ensemble.';

  @override
  String get proFeatureSoundsTitle => 'Sons des touches personnalisables';

  @override
  String get proFeatureSoundsDesc =>
      'Changez le son des touches entre Classique, Doux, Mécanique et Marimba.';

  @override
  String get proFeatureFormattingTitle => '5 styles de format numérique';

  @override
  String get proFeatureFormattingDesc =>
      'Personnalisez les séparateurs de milliers et décimaux (1,234.56, 1.234,56, 1 234.56…).';

  @override
  String get proFeatureScreenAwakeTitle => 'Garder l\'écran allumé';

  @override
  String get proFeatureScreenAwakeDesc =>
      'Empêche la mise en veille pendant vos longues sessions de calcul.';

  @override
  String get settingsProCardTitle => 'Catculadora Pro';

  @override
  String get settingsProCardActiveSubtitle =>
      'Débloqué • Toutes les fonctions Pro actives';

  @override
  String get settingsProCardLockedSubtitle =>
      'Paiement unique • 5 pelages, sons, humeurs, formats et écran allumé';

  @override
  String get audioKeySoundStyleTitle => 'Son des touches';

  @override
  String get audioKeySoundStyleSubtitle =>
      'Choisissez un clic 100 % hors ligne (Classique gratuit ; autres styles en Pro)';

  @override
  String get keySoundClassic => 'Classique';

  @override
  String get keySoundSoft => 'Doux';

  @override
  String get keySoundMechanical => 'Mécanique';

  @override
  String get keySoundMarimba => 'Marimba';

  @override
  String proPreviewCatTitle(String coat) {
    return 'Aperçu : $coat';
  }

  @override
  String proPreviewSoundTitle(String style) {
    return 'Aperçu sonore : $style';
  }

  @override
  String get proPreviewFormatTitle => 'Aperçu du format';

  @override
  String get proPreviewUnlockButton => 'Débloquer avec Pro';

  @override
  String get noteAddTooltip => 'Ajouter une note';

  @override
  String get noteEditTooltip => 'Modifier la note';

  @override
  String get noteDialogAddTitle => 'Ajouter une note';

  @override
  String get noteDialogEditTitle => 'Modifier la note';

  @override
  String get noteFieldHint => 'Ex. Loyer, courses, remise...';

  @override
  String get noteSaveError => 'Impossible d’enregistrer la note.';

  @override
  String get noteSaveButton => 'Enregistrer';

  @override
  String get noteRemoveButton => 'Supprimer';
}
