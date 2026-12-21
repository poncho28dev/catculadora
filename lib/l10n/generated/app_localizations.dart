import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('ja'),
    Locale('pt'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'Catculadora'**
  String get appTitle;

  /// No description provided for @navCalculator.
  ///
  /// In es, this message translates to:
  /// **'Calculadora'**
  String get navCalculator;

  /// No description provided for @navHistory.
  ///
  /// In es, this message translates to:
  /// **'Historial'**
  String get navHistory;

  /// No description provided for @navSettings.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get navSettings;

  /// No description provided for @historyTooltip.
  ///
  /// In es, this message translates to:
  /// **'Historial de cálculos'**
  String get historyTooltip;

  /// No description provided for @modeBasic.
  ///
  /// In es, this message translates to:
  /// **'Básica'**
  String get modeBasic;

  /// No description provided for @modeScientific.
  ///
  /// In es, this message translates to:
  /// **'Científica'**
  String get modeScientific;

  /// No description provided for @switchToScientific.
  ///
  /// In es, this message translates to:
  /// **'Cambiar a modo científico'**
  String get switchToScientific;

  /// No description provided for @switchToBasic.
  ///
  /// In es, this message translates to:
  /// **'Cambiar a modo básico'**
  String get switchToBasic;

  /// No description provided for @copiedValue.
  ///
  /// In es, this message translates to:
  /// **'Copiado: {value}'**
  String copiedValue(String value);

  /// No description provided for @semanticsError.
  ///
  /// In es, this message translates to:
  /// **'Error: {message}'**
  String semanticsError(String message);

  /// No description provided for @semanticsDisplayResult.
  ///
  /// In es, this message translates to:
  /// **'Resultado en pantalla: {value}'**
  String semanticsDisplayResult(String value);

  /// No description provided for @semanticsCopyHint.
  ///
  /// In es, this message translates to:
  /// **'Mantén presionado para copiar el resultado'**
  String get semanticsCopyHint;

  /// No description provided for @semanticsMemoryActive.
  ///
  /// In es, this message translates to:
  /// **'Memoria activa'**
  String get semanticsMemoryActive;

  /// No description provided for @semanticsProLocked.
  ///
  /// In es, this message translates to:
  /// **'Requiere Catculadora Pro'**
  String get semanticsProLocked;

  /// No description provided for @semanticsProUnlocked.
  ///
  /// In es, this message translates to:
  /// **'Desbloqueado'**
  String get semanticsProUnlocked;

  /// No description provided for @historyReuseResultHint.
  ///
  /// In es, this message translates to:
  /// **'Toca para reutilizar el resultado'**
  String get historyReuseResultHint;

  /// No description provided for @mathErrorDivisionByZero.
  ///
  /// In es, this message translates to:
  /// **'No se puede dividir entre 0'**
  String get mathErrorDivisionByZero;

  /// No description provided for @mathErrorDomain.
  ///
  /// In es, this message translates to:
  /// **'Fuera de dominio matemático'**
  String get mathErrorDomain;

  /// No description provided for @mathErrorOverflow.
  ///
  /// In es, this message translates to:
  /// **'Número demasiado grande'**
  String get mathErrorOverflow;

  /// No description provided for @mathErrorUnbalancedParentheses.
  ///
  /// In es, this message translates to:
  /// **'Paréntesis sin cerrar'**
  String get mathErrorUnbalancedParentheses;

  /// No description provided for @mathErrorSyntax.
  ///
  /// In es, this message translates to:
  /// **'Expresión incompleta'**
  String get mathErrorSyntax;

  /// No description provided for @keyClearAll.
  ///
  /// In es, this message translates to:
  /// **'Limpiar todo'**
  String get keyClearAll;

  /// No description provided for @keyParenthesis.
  ///
  /// In es, this message translates to:
  /// **'Paréntesis'**
  String get keyParenthesis;

  /// No description provided for @keyPercent.
  ///
  /// In es, this message translates to:
  /// **'Porcentaje'**
  String get keyPercent;

  /// No description provided for @keyDivide.
  ///
  /// In es, this message translates to:
  /// **'Dividir'**
  String get keyDivide;

  /// No description provided for @keyMultiply.
  ///
  /// In es, this message translates to:
  /// **'Multiplicar'**
  String get keyMultiply;

  /// No description provided for @keySubtract.
  ///
  /// In es, this message translates to:
  /// **'Restar'**
  String get keySubtract;

  /// No description provided for @keyAdd.
  ///
  /// In es, this message translates to:
  /// **'Sumar'**
  String get keyAdd;

  /// No description provided for @keyDecimal.
  ///
  /// In es, this message translates to:
  /// **'Punto decimal'**
  String get keyDecimal;

  /// No description provided for @keyBackspaceLabel.
  ///
  /// In es, this message translates to:
  /// **'Borrar'**
  String get keyBackspaceLabel;

  /// No description provided for @keyBackspaceSemantic.
  ///
  /// In es, this message translates to:
  /// **'Borrar último'**
  String get keyBackspaceSemantic;

  /// No description provided for @keyEquals.
  ///
  /// In es, this message translates to:
  /// **'Igual'**
  String get keyEquals;

  /// No description provided for @keyMemoryClear.
  ///
  /// In es, this message translates to:
  /// **'Limpiar memoria'**
  String get keyMemoryClear;

  /// No description provided for @keyMemoryRecall.
  ///
  /// In es, this message translates to:
  /// **'Recuperar memoria'**
  String get keyMemoryRecall;

  /// No description provided for @keyMemoryAdd.
  ///
  /// In es, this message translates to:
  /// **'Sumar a memoria'**
  String get keyMemoryAdd;

  /// No description provided for @keyMemorySubtract.
  ///
  /// In es, this message translates to:
  /// **'Restar de memoria'**
  String get keyMemorySubtract;

  /// No description provided for @keyAngleDegToRad.
  ///
  /// In es, this message translates to:
  /// **'Modo grados, tocar para cambiar a radianes'**
  String get keyAngleDegToRad;

  /// No description provided for @keyAngleRadToDeg.
  ///
  /// In es, this message translates to:
  /// **'Modo radianes, tocar para cambiar a grados'**
  String get keyAngleRadToDeg;

  /// No description provided for @keyOpenParen.
  ///
  /// In es, this message translates to:
  /// **'Abrir paréntesis'**
  String get keyOpenParen;

  /// No description provided for @keyCloseParen.
  ///
  /// In es, this message translates to:
  /// **'Cerrar paréntesis'**
  String get keyCloseParen;

  /// No description provided for @keyPi.
  ///
  /// In es, this message translates to:
  /// **'Pi'**
  String get keyPi;

  /// No description provided for @keyEuler.
  ///
  /// In es, this message translates to:
  /// **'Constante de Euler'**
  String get keyEuler;

  /// No description provided for @keySin.
  ///
  /// In es, this message translates to:
  /// **'Seno'**
  String get keySin;

  /// No description provided for @keyCos.
  ///
  /// In es, this message translates to:
  /// **'Coseno'**
  String get keyCos;

  /// No description provided for @keyTan.
  ///
  /// In es, this message translates to:
  /// **'Tangente'**
  String get keyTan;

  /// No description provided for @keySqrt.
  ///
  /// In es, this message translates to:
  /// **'Raíz cuadrada'**
  String get keySqrt;

  /// No description provided for @keyLn.
  ///
  /// In es, this message translates to:
  /// **'Logaritmo natural'**
  String get keyLn;

  /// No description provided for @keyLog.
  ///
  /// In es, this message translates to:
  /// **'Logaritmo base diez'**
  String get keyLog;

  /// No description provided for @keyPower.
  ///
  /// In es, this message translates to:
  /// **'Potencia'**
  String get keyPower;

  /// No description provided for @keyFactorial.
  ///
  /// In es, this message translates to:
  /// **'Factorial'**
  String get keyFactorial;

  /// No description provided for @keyInverseToggle.
  ///
  /// In es, this message translates to:
  /// **'Funciones inversas'**
  String get keyInverseToggle;

  /// No description provided for @keyAsin.
  ///
  /// In es, this message translates to:
  /// **'Arcoseno'**
  String get keyAsin;

  /// No description provided for @keyAcos.
  ///
  /// In es, this message translates to:
  /// **'Arcocoseno'**
  String get keyAcos;

  /// No description provided for @keyAtan.
  ///
  /// In es, this message translates to:
  /// **'Arcotangente'**
  String get keyAtan;

  /// No description provided for @keySquare.
  ///
  /// In es, this message translates to:
  /// **'Al cuadrado'**
  String get keySquare;

  /// No description provided for @keyExpE.
  ///
  /// In es, this message translates to:
  /// **'Exponencial base e'**
  String get keyExpE;

  /// No description provided for @keyPow10.
  ///
  /// In es, this message translates to:
  /// **'Diez elevado a x'**
  String get keyPow10;

  /// No description provided for @historyTitle.
  ///
  /// In es, this message translates to:
  /// **'Historial'**
  String get historyTitle;

  /// No description provided for @historyClearTooltip.
  ///
  /// In es, this message translates to:
  /// **'Vaciar historial'**
  String get historyClearTooltip;

  /// No description provided for @historySearchHint.
  ///
  /// In es, this message translates to:
  /// **'Buscar expresión, resultado o nota...'**
  String get historySearchHint;

  /// No description provided for @historyClearSearchTooltip.
  ///
  /// In es, this message translates to:
  /// **'Limpiar búsqueda'**
  String get historyClearSearchTooltip;

  /// No description provided for @historyLoadError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar el historial local.'**
  String get historyLoadError;

  /// No description provided for @historyLoadErrorShort.
  ///
  /// In es, this message translates to:
  /// **'No se pudo cargar el historial'**
  String get historyLoadErrorShort;

  /// No description provided for @historyLoading.
  ///
  /// In es, this message translates to:
  /// **'Cargando historial…'**
  String get historyLoading;

  /// No description provided for @historyQuickEmpty.
  ///
  /// In es, this message translates to:
  /// **'Tus cálculos recientes aparecerán aquí'**
  String get historyQuickEmpty;

  /// No description provided for @historyEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay cálculos guardados'**
  String get historyEmpty;

  /// No description provided for @historyNoMatches.
  ///
  /// In es, this message translates to:
  /// **'Sin coincidencias para \"{query}\"'**
  String historyNoMatches(String query);

  /// No description provided for @historyClearDialogTitle.
  ///
  /// In es, this message translates to:
  /// **'Vaciar historial'**
  String get historyClearDialogTitle;

  /// No description provided for @historyClearDialogContent.
  ///
  /// In es, this message translates to:
  /// **'¿Seguro que quieres eliminar todos los cálculos guardados?'**
  String get historyClearDialogContent;

  /// No description provided for @commonCancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get commonCancel;

  /// No description provided for @historyClearConfirm.
  ///
  /// In es, this message translates to:
  /// **'Vaciar'**
  String get historyClearConfirm;

  /// No description provided for @historyReuseExpressionTooltip.
  ///
  /// In es, this message translates to:
  /// **'Reutilizar expresión completa'**
  String get historyReuseExpressionTooltip;

  /// No description provided for @historyDeleteEntryTooltip.
  ///
  /// In es, this message translates to:
  /// **'Eliminar entrada'**
  String get historyDeleteEntryTooltip;

  /// No description provided for @catCoatBlackShort.
  ///
  /// In es, this message translates to:
  /// **'Negro'**
  String get catCoatBlackShort;

  /// No description provided for @catCoatBlackName.
  ///
  /// In es, this message translates to:
  /// **'Gato negro'**
  String get catCoatBlackName;

  /// No description provided for @catCoatWhiteShort.
  ///
  /// In es, this message translates to:
  /// **'Blanco'**
  String get catCoatWhiteShort;

  /// No description provided for @catCoatWhiteName.
  ///
  /// In es, this message translates to:
  /// **'Gato blanco'**
  String get catCoatWhiteName;

  /// No description provided for @catCoatOrangeShort.
  ///
  /// In es, this message translates to:
  /// **'Naranja'**
  String get catCoatOrangeShort;

  /// No description provided for @catCoatOrangeName.
  ///
  /// In es, this message translates to:
  /// **'Gato naranja'**
  String get catCoatOrangeName;

  /// No description provided for @catCoatGrayShort.
  ///
  /// In es, this message translates to:
  /// **'Gris'**
  String get catCoatGrayShort;

  /// No description provided for @catCoatGrayName.
  ///
  /// In es, this message translates to:
  /// **'Gato gris'**
  String get catCoatGrayName;

  /// No description provided for @catCoatSiameseShort.
  ///
  /// In es, this message translates to:
  /// **'Siamés'**
  String get catCoatSiameseShort;

  /// No description provided for @catCoatSiameseName.
  ///
  /// In es, this message translates to:
  /// **'Gato siamés'**
  String get catCoatSiameseName;

  /// No description provided for @catCoatCalicoShort.
  ///
  /// In es, this message translates to:
  /// **'Calicó'**
  String get catCoatCalicoShort;

  /// No description provided for @catCoatCalicoName.
  ///
  /// In es, this message translates to:
  /// **'Gato calicó'**
  String get catCoatCalicoName;

  /// No description provided for @catMoodHappy.
  ///
  /// In es, this message translates to:
  /// **'Feliz'**
  String get catMoodHappy;

  /// No description provided for @catMoodHappyDesc.
  ///
  /// In es, this message translates to:
  /// **'Estado normal al calcular o cuando regresas a usar la app.'**
  String get catMoodHappyDesc;

  /// No description provided for @catMoodHappySemantic.
  ///
  /// In es, this message translates to:
  /// **'feliz'**
  String get catMoodHappySemantic;

  /// No description provided for @catMoodConfused.
  ///
  /// In es, this message translates to:
  /// **'Confundido'**
  String get catMoodConfused;

  /// No description provided for @catMoodConfusedDesc.
  ///
  /// In es, this message translates to:
  /// **'Aparece ante un error matemático (división entre cero o sintaxis).'**
  String get catMoodConfusedDesc;

  /// No description provided for @catMoodConfusedSemantic.
  ///
  /// In es, this message translates to:
  /// **'confundido por un error matemático'**
  String get catMoodConfusedSemantic;

  /// No description provided for @catMoodSleepy.
  ///
  /// In es, this message translates to:
  /// **'Dormido'**
  String get catMoodSleepy;

  /// No description provided for @catMoodSleepyDesc.
  ///
  /// In es, this message translates to:
  /// **'Se queda dormido tras 35 segundos sin actividad.'**
  String get catMoodSleepyDesc;

  /// No description provided for @catMoodSleepySemantic.
  ///
  /// In es, this message translates to:
  /// **'dormido por inactividad'**
  String get catMoodSleepySemantic;

  /// No description provided for @catMoodSurprised.
  ///
  /// In es, this message translates to:
  /// **'Sorprendido'**
  String get catMoodSurprised;

  /// No description provided for @catMoodSurprisedDesc.
  ///
  /// In es, this message translates to:
  /// **'Reacciona cuando obtienes resultados de 1,000,000 o más.'**
  String get catMoodSurprisedDesc;

  /// No description provided for @catMoodSurprisedSemantic.
  ///
  /// In es, this message translates to:
  /// **'sorprendido por un resultado grande'**
  String get catMoodSurprisedSemantic;

  /// No description provided for @catMoodPlayful.
  ///
  /// In es, this message translates to:
  /// **'Juguetón'**
  String get catMoodPlayful;

  /// No description provided for @catMoodPlayfulDesc.
  ///
  /// In es, this message translates to:
  /// **'Se activa cuando tocas o acaricias al gato en pantalla.'**
  String get catMoodPlayfulDesc;

  /// No description provided for @catMoodPlayfulSemantic.
  ///
  /// In es, this message translates to:
  /// **'juguetón'**
  String get catMoodPlayfulSemantic;

  /// No description provided for @catAvatarPetHint.
  ///
  /// In es, this message translates to:
  /// **'Toca para acariciar a la mascota'**
  String get catAvatarPetHint;

  /// No description provided for @settingsTitle.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get settingsTitle;

  /// No description provided for @settingsSectionConfig.
  ///
  /// In es, this message translates to:
  /// **'Configuración'**
  String get settingsSectionConfig;

  /// No description provided for @settingsSectionGuidesPrivacy.
  ///
  /// In es, this message translates to:
  /// **'Guías y Privacidad'**
  String get settingsSectionGuidesPrivacy;

  /// No description provided for @settingsCatTitle.
  ///
  /// In es, this message translates to:
  /// **'Mascota y Color'**
  String get settingsCatTitle;

  /// No description provided for @settingsCatHiddenSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Oculta • Modo Profesional activo'**
  String get settingsCatHiddenSubtitle;

  /// No description provided for @settingsAppearanceTitle.
  ///
  /// In es, this message translates to:
  /// **'Apariencia y Pantalla'**
  String get settingsAppearanceTitle;

  /// No description provided for @settingsThemeSummary.
  ///
  /// In es, this message translates to:
  /// **'Tema {theme}'**
  String settingsThemeSummary(String theme);

  /// No description provided for @settingsScreenAwakeTag.
  ///
  /// In es, this message translates to:
  /// **'Pantalla encendida'**
  String get settingsScreenAwakeTag;

  /// No description provided for @settingsPortraitOnlyTag.
  ///
  /// In es, this message translates to:
  /// **'Solo vertical'**
  String get settingsPortraitOnlyTag;

  /// No description provided for @settingsAudioTitle.
  ///
  /// In es, this message translates to:
  /// **'Sonido y Vibración'**
  String get settingsAudioTitle;

  /// No description provided for @settingsHapticsOn.
  ///
  /// In es, this message translates to:
  /// **'Vibración activa'**
  String get settingsHapticsOn;

  /// No description provided for @settingsHapticsOff.
  ///
  /// In es, this message translates to:
  /// **'Sin vibración'**
  String get settingsHapticsOff;

  /// No description provided for @settingsSoundOn.
  ///
  /// In es, this message translates to:
  /// **'Sonidos activos'**
  String get settingsSoundOn;

  /// No description provided for @settingsSoundOff.
  ///
  /// In es, this message translates to:
  /// **'Sin sonido'**
  String get settingsSoundOff;

  /// No description provided for @settingsCalculationTitle.
  ///
  /// In es, this message translates to:
  /// **'Cálculo y Formato'**
  String get settingsCalculationTitle;

  /// No description provided for @settingsReplayOnboardingTitle.
  ///
  /// In es, this message translates to:
  /// **'Ver guía de bienvenida'**
  String get settingsReplayOnboardingTitle;

  /// No description provided for @settingsReplayOnboardingSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Repasa el recorrido inicial de Catculadora'**
  String get settingsReplayOnboardingSubtitle;

  /// No description provided for @settingsReplayTourTitle.
  ///
  /// In es, this message translates to:
  /// **'Ver recorrido de funciones'**
  String get settingsReplayTourTitle;

  /// No description provided for @settingsReplayTourSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Muestra de nuevo las funciones sobre la calculadora'**
  String get settingsReplayTourSubtitle;

  /// No description provided for @settingsMemoryGuideTitle.
  ///
  /// In es, this message translates to:
  /// **'Guía interactiva de memoria'**
  String get settingsMemoryGuideTitle;

  /// No description provided for @settingsMemoryGuideSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Aprende practicando cómo usar MC, MR, M+ y M−'**
  String get settingsMemoryGuideSubtitle;

  /// No description provided for @settingsPrivacyTitle.
  ///
  /// In es, this message translates to:
  /// **'Política de privacidad'**
  String get settingsPrivacyTitle;

  /// No description provided for @settingsPrivacySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Se abre en el navegador externo'**
  String get settingsPrivacySubtitle;

  /// No description provided for @settingsPrivacyCopyFallback.
  ///
  /// In es, this message translates to:
  /// **'No se pudo abrir el navegador. Enlace copiado al portapapeles.'**
  String get settingsPrivacyCopyFallback;

  /// No description provided for @settingsAboutTitle.
  ///
  /// In es, this message translates to:
  /// **'Catculadora • Sin anuncios y Offline'**
  String get settingsAboutTitle;

  /// No description provided for @settingsAboutSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Sin anuncios ni suscripciones. Cálculos 100 % offline con actualización Pro opcional de pago único.'**
  String get settingsAboutSubtitle;

  /// No description provided for @catSettingsColorTitle.
  ///
  /// In es, this message translates to:
  /// **'Color de tu gato'**
  String get catSettingsColorTitle;

  /// No description provided for @catSettingsHiddenStatus.
  ///
  /// In es, this message translates to:
  /// **'Oculta (Modo Profesional activo)'**
  String get catSettingsHiddenStatus;

  /// No description provided for @catSettingsSelectedStatus.
  ///
  /// In es, this message translates to:
  /// **'{catName} seleccionado'**
  String catSettingsSelectedStatus(String catName);

  /// No description provided for @catSettingsProModeTitle.
  ///
  /// In es, this message translates to:
  /// **'Modo Profesional'**
  String get catSettingsProModeTitle;

  /// No description provided for @catSettingsProModeSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Oculta la mascota y las decoraciones kawaii para una interfaz completamente sobria'**
  String get catSettingsProModeSubtitle;

  /// No description provided for @catSettingsMoodsSectionTitle.
  ///
  /// In es, this message translates to:
  /// **'Estados de tu gato'**
  String get catSettingsMoodsSectionTitle;

  /// No description provided for @catSettingsReactiveMoodsTitle.
  ///
  /// In es, this message translates to:
  /// **'Estados reactivos'**
  String get catSettingsReactiveMoodsTitle;

  /// No description provided for @catSettingsReactiveAllOn.
  ///
  /// In es, this message translates to:
  /// **'Todos activos ({count} de {total}) • Desactívalos juntos o uno por uno'**
  String catSettingsReactiveAllOn(int count, int total);

  /// No description provided for @catSettingsReactiveAllOff.
  ///
  /// In es, this message translates to:
  /// **'Todos desactivados • El gato permanece en estado Feliz'**
  String get catSettingsReactiveAllOff;

  /// No description provided for @catSettingsReactivePartial.
  ///
  /// In es, this message translates to:
  /// **'{count} de {total} activos'**
  String catSettingsReactivePartial(int count, int total);

  /// No description provided for @catSettingsBaseBadge.
  ///
  /// In es, this message translates to:
  /// **'Base'**
  String get catSettingsBaseBadge;

  /// No description provided for @appearanceThemeTitle.
  ///
  /// In es, this message translates to:
  /// **'Tema de la aplicación'**
  String get appearanceThemeTitle;

  /// No description provided for @appearanceThemeSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Elige entre modo claro, oscuro o seguir el tema y la paleta de colores del sistema'**
  String get appearanceThemeSubtitle;

  /// No description provided for @themeSystem.
  ///
  /// In es, this message translates to:
  /// **'Sistema'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get themeDark;

  /// No description provided for @appearanceLanguageTitle.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get appearanceLanguageTitle;

  /// No description provided for @appearanceLanguageSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Sigue el idioma del sistema o elige uno manualmente'**
  String get appearanceLanguageSubtitle;

  /// No description provided for @languageSystem.
  ///
  /// In es, this message translates to:
  /// **'Sistema'**
  String get languageSystem;

  /// No description provided for @appearanceKeepScreenOnTitle.
  ///
  /// In es, this message translates to:
  /// **'Mantener pantalla encendida'**
  String get appearanceKeepScreenOnTitle;

  /// No description provided for @appearanceKeepScreenOnSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Evita que la pantalla se apague mientras usas la calculadora'**
  String get appearanceKeepScreenOnSubtitle;

  /// No description provided for @appearanceAllowRotationTitle.
  ///
  /// In es, this message translates to:
  /// **'Permitir girar la pantalla'**
  String get appearanceAllowRotationTitle;

  /// No description provided for @appearanceAllowRotationSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Actívalo para rotar a modo horizontal o desactívalo para fijar en vertical'**
  String get appearanceAllowRotationSubtitle;

  /// No description provided for @audioHapticsTitle.
  ///
  /// In es, this message translates to:
  /// **'Respuesta háptica'**
  String get audioHapticsTitle;

  /// No description provided for @audioHapticsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Vibración táctil suave al pulsar teclas y controles'**
  String get audioHapticsSubtitle;

  /// No description provided for @audioSoundTitle.
  ///
  /// In es, this message translates to:
  /// **'Sonido de teclas'**
  String get audioSoundTitle;

  /// No description provided for @audioSoundSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Efectos suaves al pulsar teclas sin interrumpir tu música'**
  String get audioSoundSubtitle;

  /// No description provided for @audioCatSoundTitle.
  ///
  /// In es, this message translates to:
  /// **'Sonido del gato'**
  String get audioCatSoundTitle;

  /// No description provided for @audioCatSoundSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Sonido suave al tocar o acariciar al gato en pantalla'**
  String get audioCatSoundSubtitle;

  /// No description provided for @calcAngleUnitTitle.
  ///
  /// In es, this message translates to:
  /// **'Unidad angular por defecto'**
  String get calcAngleUnitTitle;

  /// No description provided for @calcAngleUnitSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Se aplica a funciones trigonométricas (sin, cos, tan) al iniciar'**
  String get calcAngleUnitSubtitle;

  /// No description provided for @calcAngleDegrees.
  ///
  /// In es, this message translates to:
  /// **'Grados (DEG)'**
  String get calcAngleDegrees;

  /// No description provided for @calcAngleRadians.
  ///
  /// In es, this message translates to:
  /// **'Radianes (RAD)'**
  String get calcAngleRadians;

  /// No description provided for @calcNumberFormatTitle.
  ///
  /// In es, this message translates to:
  /// **'Separador de miles y decimal'**
  String get calcNumberFormatTitle;

  /// No description provided for @groupingCommaDotDesc.
  ///
  /// In es, this message translates to:
  /// **'Coma miles · punto decimal'**
  String get groupingCommaDotDesc;

  /// No description provided for @groupingDotCommaDesc.
  ///
  /// In es, this message translates to:
  /// **'Punto miles · coma decimal'**
  String get groupingDotCommaDesc;

  /// No description provided for @groupingSpaceDotDesc.
  ///
  /// In es, this message translates to:
  /// **'Espacio miles · punto decimal'**
  String get groupingSpaceDotDesc;

  /// No description provided for @groupingSpaceCommaDesc.
  ///
  /// In es, this message translates to:
  /// **'Espacio miles · coma decimal'**
  String get groupingSpaceCommaDesc;

  /// No description provided for @groupingNoneDesc.
  ///
  /// In es, this message translates to:
  /// **'Sin separador de miles'**
  String get groupingNoneDesc;

  /// No description provided for @onboardingSkip.
  ///
  /// In es, this message translates to:
  /// **'Omitir'**
  String get onboardingSkip;

  /// No description provided for @onboardingClose.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get onboardingClose;

  /// No description provided for @onboardingBack.
  ///
  /// In es, this message translates to:
  /// **'Atrás'**
  String get onboardingBack;

  /// No description provided for @onboardingNext.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get onboardingNext;

  /// No description provided for @onboardingDone.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get onboardingDone;

  /// No description provided for @onboardingStart.
  ///
  /// In es, this message translates to:
  /// **'Empezar a calcular'**
  String get onboardingStart;

  /// No description provided for @onboardingStepWelcomeTitle.
  ///
  /// In es, this message translates to:
  /// **'¡Bienvenido a Catculadora!'**
  String get onboardingStepWelcomeTitle;

  /// No description provided for @onboardingStepWelcomeSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Tu calculadora exacta, sin anuncios y de cálculo 100 % offline, acompañada por un gato interactivo que reacciona a tus resultados.'**
  String get onboardingStepWelcomeSubtitle;

  /// No description provided for @onboardingStepFeaturesTitle.
  ///
  /// In es, this message translates to:
  /// **'Precisión y orden en cada cálculo'**
  String get onboardingStepFeaturesTitle;

  /// No description provided for @onboardingStepFeaturesSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Alterna entre modo Básico y Científico, usa teclas de memoria y recupera tus operaciones en el historial local.'**
  String get onboardingStepFeaturesSubtitle;

  /// No description provided for @onboardingStepPersonalizeTitle.
  ///
  /// In es, this message translates to:
  /// **'Hazla tuya'**
  String get onboardingStepPersonalizeTitle;

  /// No description provided for @onboardingStepPersonalizeSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Ajusta tu tema favorito, los sonidos o el Modo Profesional. Todo está incluido y podrás cambiarlo cuando quieras en Ajustes.'**
  String get onboardingStepPersonalizeSubtitle;

  /// No description provided for @onboardingPetHint.
  ///
  /// In es, this message translates to:
  /// **'Toca al gato para saludar'**
  String get onboardingPetHint;

  /// No description provided for @onboardingBadgeOffline.
  ///
  /// In es, this message translates to:
  /// **'100 % Offline'**
  String get onboardingBadgeOffline;

  /// No description provided for @onboardingBadgeFree.
  ///
  /// In es, this message translates to:
  /// **'Sin anuncios'**
  String get onboardingBadgeFree;

  /// No description provided for @onboardingPreviewModes.
  ///
  /// In es, this message translates to:
  /// **'Básica • Científica'**
  String get onboardingPreviewModes;

  /// No description provided for @onboardingPreviewNoteSample.
  ///
  /// In es, this message translates to:
  /// **'Ejemplo exacto'**
  String get onboardingPreviewNoteSample;

  /// No description provided for @onboardingCapScientificTitle.
  ///
  /// In es, this message translates to:
  /// **'Modo Científico'**
  String get onboardingCapScientificTitle;

  /// No description provided for @onboardingCapScientificDetail.
  ///
  /// In es, this message translates to:
  /// **'Trigonometría, logaritmos, potencias y factoriales.'**
  String get onboardingCapScientificDetail;

  /// No description provided for @onboardingCapMemoryTitle.
  ///
  /// In es, this message translates to:
  /// **'Memoria rápida'**
  String get onboardingCapMemoryTitle;

  /// No description provided for @onboardingCapMemoryDetail.
  ///
  /// In es, this message translates to:
  /// **'Teclas MC, MR, M+ y M− siempre visibles.'**
  String get onboardingCapMemoryDetail;

  /// No description provided for @onboardingCapHistoryTitle.
  ///
  /// In es, this message translates to:
  /// **'Historial con búsqueda'**
  String get onboardingCapHistoryTitle;

  /// No description provided for @onboardingCapHistoryDetail.
  ///
  /// In es, this message translates to:
  /// **'Guarda tus cálculos localmente, añade notas y búscalos al instante.'**
  String get onboardingCapHistoryDetail;

  /// No description provided for @onboardingChooseCat.
  ///
  /// In es, this message translates to:
  /// **'Elige tu gato'**
  String get onboardingChooseCat;

  /// No description provided for @onboardingKeySoundsTitle.
  ///
  /// In es, this message translates to:
  /// **'Sonidos de teclas'**
  String get onboardingKeySoundsTitle;

  /// No description provided for @onboardingKeySoundsSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Tonos suaves 100 % offline al pulsar'**
  String get onboardingKeySoundsSubtitle;

  /// No description provided for @tourQuickGuideProgress.
  ///
  /// In es, this message translates to:
  /// **'Guía rápida • {current} de {total}'**
  String tourQuickGuideProgress(int current, int total);

  /// No description provided for @tourTryMemoryGuide.
  ///
  /// In es, this message translates to:
  /// **'Probar guía interactiva'**
  String get tourTryMemoryGuide;

  /// No description provided for @tourGotIt.
  ///
  /// In es, this message translates to:
  /// **'¡Entendido!'**
  String get tourGotIt;

  /// No description provided for @tourCatTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu gato interactivo'**
  String get tourCatTitle;

  /// No description provided for @tourCatDesc.
  ///
  /// In es, this message translates to:
  /// **'Tócalo cuando quieras para acariciarlo. También reacciona a tus resultados grandes, errores e inactividad.'**
  String get tourCatDesc;

  /// No description provided for @tourModeTitle.
  ///
  /// In es, this message translates to:
  /// **'Modo Básico y Científico'**
  String get tourModeTitle;

  /// No description provided for @tourModeDesc.
  ///
  /// In es, this message translates to:
  /// **'Toca aquí para alternar al instante entre la calculadora básica y las funciones científicas (sin, cos, √, xʸ, !).'**
  String get tourModeDesc;

  /// No description provided for @tourDisplayTitle.
  ///
  /// In es, this message translates to:
  /// **'Resultado en vivo, copia y notas'**
  String get tourDisplayTitle;

  /// No description provided for @tourDisplayDesc.
  ///
  /// In es, this message translates to:
  /// **'Mira la vista previa mientras escribes, mantén presionado para copiar el resultado o toca el ícono de nota tras pulsar = para etiquetar el cálculo y buscarlo en el Historial.'**
  String get tourDisplayDesc;

  /// No description provided for @tourMemoryTitle.
  ///
  /// In es, this message translates to:
  /// **'Barra de memoria'**
  String get tourMemoryTitle;

  /// No description provided for @tourMemoryDesc.
  ///
  /// In es, this message translates to:
  /// **'Usa M+ y M− para acumular valores, MR para recuperar el número guardado y MC para limpiar la memoria.'**
  String get tourMemoryDesc;

  /// No description provided for @tourActionsTitle.
  ///
  /// In es, this message translates to:
  /// **'Historial y Ajustes'**
  String get tourActionsTitle;

  /// No description provided for @tourActionsDesc.
  ///
  /// In es, this message translates to:
  /// **'Abre tu Historial local para buscar y reutilizar cálculos, o entra a Ajustes para personalizar tema, gato, sonido y formato numérico.'**
  String get tourActionsDesc;

  /// No description provided for @memoryGuideTitle.
  ///
  /// In es, this message translates to:
  /// **'Guía de memoria'**
  String get memoryGuideTitle;

  /// No description provided for @memoryGuideModeGuide.
  ///
  /// In es, this message translates to:
  /// **'Guía'**
  String get memoryGuideModeGuide;

  /// No description provided for @memoryGuideModeFree.
  ///
  /// In es, this message translates to:
  /// **'Libre'**
  String get memoryGuideModeFree;

  /// No description provided for @memoryGuideStepProgress.
  ///
  /// In es, this message translates to:
  /// **'Paso {current} de {total}'**
  String memoryGuideStepProgress(int current, int total);

  /// No description provided for @memoryGuideNextStep.
  ///
  /// In es, this message translates to:
  /// **'Siguiente paso'**
  String get memoryGuideNextStep;

  /// No description provided for @memoryGuideSeeSummary.
  ///
  /// In es, this message translates to:
  /// **'Ver resumen'**
  String get memoryGuideSeeSummary;

  /// No description provided for @memoryGuideOnScreen.
  ///
  /// In es, this message translates to:
  /// **'En pantalla'**
  String get memoryGuideOnScreen;

  /// No description provided for @memoryGuideChooseNumber.
  ///
  /// In es, this message translates to:
  /// **'Elige un número en pantalla'**
  String get memoryGuideChooseNumber;

  /// No description provided for @memoryGuideClearZero.
  ///
  /// In es, this message translates to:
  /// **'Limpiar (0)'**
  String get memoryGuideClearZero;

  /// No description provided for @memoryGuideTapLabel.
  ///
  /// In es, this message translates to:
  /// **'Toca'**
  String get memoryGuideTapLabel;

  /// No description provided for @memoryGuideFreeIntro.
  ///
  /// In es, this message translates to:
  /// **'Prueba libremente: cambia el número en pantalla y toca M+, M−, MR o MC.'**
  String get memoryGuideFreeIntro;

  /// No description provided for @memoryGuideWrongKeyHint.
  ///
  /// In es, this message translates to:
  /// **'Esa es {actionLabel} ({actionTitle}). En este paso prueba pulsar {expectedLabel}.'**
  String memoryGuideWrongKeyHint(
    String actionLabel,
    String actionTitle,
    String expectedLabel,
  );

  /// No description provided for @memoryGuideFreeAddFeedback.
  ///
  /// In es, this message translates to:
  /// **'M+ sumó {screenValue} → Memoria ahora vale {memoryValue}.'**
  String memoryGuideFreeAddFeedback(int screenValue, int memoryValue);

  /// No description provided for @memoryGuideFreeSubFeedback.
  ///
  /// In es, this message translates to:
  /// **'M− restó {screenValue} → Memoria ahora vale {memoryValue}.'**
  String memoryGuideFreeSubFeedback(int screenValue, int memoryValue);

  /// No description provided for @memoryGuideFreeRecallFeedback.
  ///
  /// In es, this message translates to:
  /// **'MR recuperó {memoryValue} y lo puso en pantalla.'**
  String memoryGuideFreeRecallFeedback(int memoryValue);

  /// No description provided for @memoryGuideFreeClearFeedback.
  ///
  /// In es, this message translates to:
  /// **'MC limpió la memoria a 0.'**
  String get memoryGuideFreeClearFeedback;

  /// No description provided for @memoryGuideDoneTitle.
  ///
  /// In es, this message translates to:
  /// **'¡Ya dominas la memoria!'**
  String get memoryGuideDoneTitle;

  /// No description provided for @memoryGuideDoneBody.
  ///
  /// In es, this message translates to:
  /// **'Ahora puedes acumular subtotales, restar descuentos y recuperar resultados en cualquier momento desde la barra superior del teclado.'**
  String get memoryGuideDoneBody;

  /// No description provided for @memoryGuideDoneBack.
  ///
  /// In es, this message translates to:
  /// **'Volver'**
  String get memoryGuideDoneBack;

  /// No description provided for @memoryGuideDonePractice.
  ///
  /// In es, this message translates to:
  /// **'Practicar libremente'**
  String get memoryGuideDonePractice;

  /// No description provided for @memoryGuideDoneRestart.
  ///
  /// In es, this message translates to:
  /// **'Repetir guía'**
  String get memoryGuideDoneRestart;

  /// No description provided for @memoryGuideCheatSheetTitle.
  ///
  /// In es, this message translates to:
  /// **'Resumen rápido'**
  String get memoryGuideCheatSheetTitle;

  /// No description provided for @memoryGuideCheatAdd.
  ///
  /// In es, this message translates to:
  /// **'Suma el valor actual en pantalla a la memoria.'**
  String get memoryGuideCheatAdd;

  /// No description provided for @memoryGuideCheatSub.
  ///
  /// In es, this message translates to:
  /// **'Resta el valor actual en pantalla de la memoria.'**
  String get memoryGuideCheatSub;

  /// No description provided for @memoryGuideCheatRecall.
  ///
  /// In es, this message translates to:
  /// **'Inserta el valor guardado en memoria en tu cálculo.'**
  String get memoryGuideCheatRecall;

  /// No description provided for @memoryGuideCheatClear.
  ///
  /// In es, this message translates to:
  /// **'Borra la memoria y la reinicia a 0.'**
  String get memoryGuideCheatClear;

  /// No description provided for @memoryGuideStep1Title.
  ///
  /// In es, this message translates to:
  /// **'Guarda un valor con M+'**
  String get memoryGuideStep1Title;

  /// No description provided for @memoryGuideStep1Instruction.
  ///
  /// In es, this message translates to:
  /// **'Imagina que tienes un gasto de 100 en pantalla. Pulsa M+ para sumarlo y guardarlo en la memoria.'**
  String get memoryGuideStep1Instruction;

  /// No description provided for @memoryGuideStep1Feedback.
  ///
  /// In es, this message translates to:
  /// **'¡Listo! La memoria ahora guarda 100.'**
  String get memoryGuideStep1Feedback;

  /// No description provided for @memoryGuideStep2Title.
  ///
  /// In es, this message translates to:
  /// **'Acumula otro gasto con M+'**
  String get memoryGuideStep2Title;

  /// No description provided for @memoryGuideStep2Instruction.
  ///
  /// In es, this message translates to:
  /// **'Ahora calculaste otro gasto de 25. Pulsa M+ de nuevo para acumularlo sin perder los 100 anteriores (100 + 25).'**
  String get memoryGuideStep2Instruction;

  /// No description provided for @memoryGuideStep2Feedback.
  ///
  /// In es, this message translates to:
  /// **'¡Genial! La memoria acumuló 125 automáticamente.'**
  String get memoryGuideStep2Feedback;

  /// No description provided for @memoryGuideStep3Title.
  ///
  /// In es, this message translates to:
  /// **'Resta un descuento con M−'**
  String get memoryGuideStep3Title;

  /// No description provided for @memoryGuideStep3Instruction.
  ///
  /// In es, this message translates to:
  /// **'Recibiste un descuento de 15. Pulsa M− para restarlo directamente del total guardado (125 − 15).'**
  String get memoryGuideStep3Instruction;

  /// No description provided for @memoryGuideStep3Feedback.
  ///
  /// In es, this message translates to:
  /// **'¡Exacto! La memoria quedó en 110.'**
  String get memoryGuideStep3Feedback;

  /// No description provided for @memoryGuideStep4Title.
  ///
  /// In es, this message translates to:
  /// **'Recupera tu total con MR'**
  String get memoryGuideStep4Title;

  /// No description provided for @memoryGuideStep4Instruction.
  ///
  /// In es, this message translates to:
  /// **'Aunque limpies la pantalla (0), tu total sigue guardado. Pulsa MR para traer 110 de vuelta a la pantalla.'**
  String get memoryGuideStep4Instruction;

  /// No description provided for @memoryGuideStep4Feedback.
  ///
  /// In es, this message translates to:
  /// **'¡Perfecto! MR trajo 110 a la pantalla para seguir calculando.'**
  String get memoryGuideStep4Feedback;

  /// No description provided for @memoryGuideStep5Title.
  ///
  /// In es, this message translates to:
  /// **'Limpia la memoria con MC'**
  String get memoryGuideStep5Title;

  /// No description provided for @memoryGuideStep5Instruction.
  ///
  /// In es, this message translates to:
  /// **'Cuando termines tu cuenta, pulsa MC para vaciar la memoria y dejarla lista en 0.'**
  String get memoryGuideStep5Instruction;

  /// No description provided for @memoryGuideStep5Feedback.
  ///
  /// In es, this message translates to:
  /// **'¡Completado! La memoria volvió a 0.'**
  String get memoryGuideStep5Feedback;

  /// No description provided for @proBadge.
  ///
  /// In es, this message translates to:
  /// **'PRO'**
  String get proBadge;

  /// No description provided for @proScreenTitle.
  ///
  /// In es, this message translates to:
  /// **'Catculadora Pro'**
  String get proScreenTitle;

  /// No description provided for @proHeroSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Un solo pago para siempre. Sin anuncios, sin suscripciones y funciona 100 % offline una vez desbloqueado.'**
  String get proHeroSubtitle;

  /// No description provided for @proActiveBannerTitle.
  ///
  /// In es, this message translates to:
  /// **'¡Catculadora Pro activo!'**
  String get proActiveBannerTitle;

  /// No description provided for @proActiveBannerSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Tienes todas las funciones Pro desbloqueadas para siempre. ¡Gracias por apoyar el proyecto!'**
  String get proActiveBannerSubtitle;

  /// No description provided for @proBuyButtonWithPrice.
  ///
  /// In es, this message translates to:
  /// **'Desbloquear Pro • {price}'**
  String proBuyButtonWithPrice(String price);

  /// No description provided for @proBuyButtonDefault.
  ///
  /// In es, this message translates to:
  /// **'Desbloquear Catculadora Pro (pago único)'**
  String get proBuyButtonDefault;

  /// No description provided for @proRestoreButton.
  ///
  /// In es, this message translates to:
  /// **'Restaurar compras'**
  String get proRestoreButton;

  /// No description provided for @proOneTimeNote.
  ///
  /// In es, this message translates to:
  /// **'Pago único mediante Google Play • Sin suscripciones ni cargos recurrentes.'**
  String get proOneTimeNote;

  /// No description provided for @proStoreUnavailable.
  ///
  /// In es, this message translates to:
  /// **'Google Play no está disponible en este momento. Conéctate a internet para comprar o restaurar.'**
  String get proStoreUnavailable;

  /// No description provided for @proProductNotFound.
  ///
  /// In es, this message translates to:
  /// **'El producto Catculadora Pro aún no está publicado en Google Play Console.'**
  String get proProductNotFound;

  /// No description provided for @proPurchasePending.
  ///
  /// In es, this message translates to:
  /// **'Tu compra está pendiente de confirmación en Google Play.'**
  String get proPurchasePending;

  /// No description provided for @proPurchaseCancelled.
  ///
  /// In es, this message translates to:
  /// **'Compra cancelada.'**
  String get proPurchaseCancelled;

  /// No description provided for @proPurchaseError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo completar la compra. Inténtalo de nuevo.'**
  String get proPurchaseError;

  /// No description provided for @proPurchaseUnlocked.
  ///
  /// In es, this message translates to:
  /// **'¡Listo! Catculadora Pro desbloqueado.'**
  String get proPurchaseUnlocked;

  /// No description provided for @proNothingToRestore.
  ///
  /// In es, this message translates to:
  /// **'No se encontraron compras previas de Catculadora Pro en esta cuenta de Google Play.'**
  String get proNothingToRestore;

  /// No description provided for @proVerificationFailed.
  ///
  /// In es, this message translates to:
  /// **'No se pudo verificar tu compra con Google Play. Comprueba tu cuenta e inténtalo de nuevo.'**
  String get proVerificationFailed;

  /// No description provided for @proFeatureCoatsTitle.
  ///
  /// In es, this message translates to:
  /// **'5 pelajes extra de gato'**
  String get proFeatureCoatsTitle;

  /// No description provided for @proFeatureCoatsDesc.
  ///
  /// In es, this message translates to:
  /// **'Desbloquea Blanco, Naranja, Gris, Siamés y Calicó además del Gato negro.'**
  String get proFeatureCoatsDesc;

  /// No description provided for @proFeatureMoodsTitle.
  ///
  /// In es, this message translates to:
  /// **'Control de estados del gato'**
  String get proFeatureMoodsTitle;

  /// No description provided for @proFeatureMoodsDesc.
  ///
  /// In es, this message translates to:
  /// **'Activa o desactiva cada estado reactivo individualmente o todos juntos.'**
  String get proFeatureMoodsDesc;

  /// No description provided for @proFeatureSoundsTitle.
  ///
  /// In es, this message translates to:
  /// **'Sonidos personalizables de teclas'**
  String get proFeatureSoundsTitle;

  /// No description provided for @proFeatureSoundsDesc.
  ///
  /// In es, this message translates to:
  /// **'Cambia el sonido de las teclas entre Clásico, Suave, Mecánico y Marimba.'**
  String get proFeatureSoundsDesc;

  /// No description provided for @proFeatureFormattingTitle.
  ///
  /// In es, this message translates to:
  /// **'5 estilos de formato numérico'**
  String get proFeatureFormattingTitle;

  /// No description provided for @proFeatureFormattingDesc.
  ///
  /// In es, this message translates to:
  /// **'Personaliza separadores de miles y decimales (1,234.56, 1.234,56, 1 234.56 y más).'**
  String get proFeatureFormattingDesc;

  /// No description provided for @proFeatureScreenAwakeTitle.
  ///
  /// In es, this message translates to:
  /// **'Mantener pantalla encendida'**
  String get proFeatureScreenAwakeTitle;

  /// No description provided for @proFeatureScreenAwakeDesc.
  ///
  /// In es, this message translates to:
  /// **'Evita que la pantalla se apague durante sesiones largas de cálculo.'**
  String get proFeatureScreenAwakeDesc;

  /// No description provided for @settingsProCardTitle.
  ///
  /// In es, this message translates to:
  /// **'Catculadora Pro'**
  String get settingsProCardTitle;

  /// No description provided for @settingsProCardActiveSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Desbloqueado • Todas las funciones Pro activas'**
  String get settingsProCardActiveSubtitle;

  /// No description provided for @settingsProCardLockedSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Pago único • 5 pelajes extra, sonidos, estados, formatos y pantalla encendida'**
  String get settingsProCardLockedSubtitle;

  /// No description provided for @audioKeySoundStyleTitle.
  ///
  /// In es, this message translates to:
  /// **'Sonido de las teclas'**
  String get audioKeySoundStyleTitle;

  /// No description provided for @audioKeySoundStyleSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Elige el estilo de clic 100 % offline (Clásico gratis; más estilos en Pro)'**
  String get audioKeySoundStyleSubtitle;

  /// No description provided for @keySoundClassic.
  ///
  /// In es, this message translates to:
  /// **'Clásico'**
  String get keySoundClassic;

  /// No description provided for @keySoundSoft.
  ///
  /// In es, this message translates to:
  /// **'Suave'**
  String get keySoundSoft;

  /// No description provided for @keySoundMechanical.
  ///
  /// In es, this message translates to:
  /// **'Mecánico'**
  String get keySoundMechanical;

  /// No description provided for @keySoundMarimba.
  ///
  /// In es, this message translates to:
  /// **'Marimba'**
  String get keySoundMarimba;

  /// No description provided for @proPreviewCatTitle.
  ///
  /// In es, this message translates to:
  /// **'Vista previa: {coat}'**
  String proPreviewCatTitle(String coat);

  /// No description provided for @proPreviewSoundTitle.
  ///
  /// In es, this message translates to:
  /// **'Muestra de sonido: {style}'**
  String proPreviewSoundTitle(String style);

  /// No description provided for @proPreviewFormatTitle.
  ///
  /// In es, this message translates to:
  /// **'Vista previa de formato'**
  String get proPreviewFormatTitle;

  /// No description provided for @proPreviewUnlockButton.
  ///
  /// In es, this message translates to:
  /// **'Desbloquear con Pro'**
  String get proPreviewUnlockButton;

  /// No description provided for @noteAddTooltip.
  ///
  /// In es, this message translates to:
  /// **'Añadir nota'**
  String get noteAddTooltip;

  /// No description provided for @noteEditTooltip.
  ///
  /// In es, this message translates to:
  /// **'Editar nota'**
  String get noteEditTooltip;

  /// No description provided for @noteDialogAddTitle.
  ///
  /// In es, this message translates to:
  /// **'Añadir nota'**
  String get noteDialogAddTitle;

  /// No description provided for @noteDialogEditTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar nota'**
  String get noteDialogEditTitle;

  /// No description provided for @noteFieldHint.
  ///
  /// In es, this message translates to:
  /// **'Ej. Renta, súper, descuento...'**
  String get noteFieldHint;

  /// No description provided for @noteSaveError.
  ///
  /// In es, this message translates to:
  /// **'No se pudo guardar la nota.'**
  String get noteSaveError;

  /// No description provided for @noteSaveButton.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get noteSaveButton;

  /// No description provided for @noteRemoveButton.
  ///
  /// In es, this message translates to:
  /// **'Quitar'**
  String get noteRemoveButton;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es', 'fr', 'ja', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'ja':
      return AppLocalizationsJa();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
