// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Catculadora';

  @override
  String get navCalculator => 'Calculadora';

  @override
  String get navHistory => 'Historial';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get historyTooltip => 'Historial de cálculos';

  @override
  String get modeBasic => 'Básica';

  @override
  String get modeScientific => 'Científica';

  @override
  String get switchToScientific => 'Cambiar a modo científico';

  @override
  String get switchToBasic => 'Cambiar a modo básico';

  @override
  String copiedValue(String value) {
    return 'Copiado: $value';
  }

  @override
  String semanticsError(String message) {
    return 'Error: $message';
  }

  @override
  String semanticsDisplayResult(String value) {
    return 'Resultado en pantalla: $value';
  }

  @override
  String get semanticsCopyHint => 'Mantén presionado para copiar el resultado';

  @override
  String get semanticsMemoryActive => 'Memoria activa';

  @override
  String get semanticsProLocked => 'Requiere Catculadora Pro';

  @override
  String get semanticsProUnlocked => 'Desbloqueado';

  @override
  String get historyReuseResultHint => 'Toca para reutilizar el resultado';

  @override
  String get mathErrorDivisionByZero => 'No se puede dividir entre 0';

  @override
  String get mathErrorDomain => 'Fuera de dominio matemático';

  @override
  String get mathErrorOverflow => 'Número demasiado grande';

  @override
  String get mathErrorUnbalancedParentheses => 'Paréntesis sin cerrar';

  @override
  String get mathErrorSyntax => 'Expresión incompleta';

  @override
  String get keyClearAll => 'Limpiar todo';

  @override
  String get keyParenthesis => 'Paréntesis';

  @override
  String get keyPercent => 'Porcentaje';

  @override
  String get keyDivide => 'Dividir';

  @override
  String get keyMultiply => 'Multiplicar';

  @override
  String get keySubtract => 'Restar';

  @override
  String get keyAdd => 'Sumar';

  @override
  String get keyDecimal => 'Punto decimal';

  @override
  String get keyBackspaceLabel => 'Borrar';

  @override
  String get keyBackspaceSemantic => 'Borrar último';

  @override
  String get keyEquals => 'Igual';

  @override
  String get keyMemoryClear => 'Limpiar memoria';

  @override
  String get keyMemoryRecall => 'Recuperar memoria';

  @override
  String get keyMemoryAdd => 'Sumar a memoria';

  @override
  String get keyMemorySubtract => 'Restar de memoria';

  @override
  String get keyAngleDegToRad => 'Modo grados, tocar para cambiar a radianes';

  @override
  String get keyAngleRadToDeg => 'Modo radianes, tocar para cambiar a grados';

  @override
  String get keyOpenParen => 'Abrir paréntesis';

  @override
  String get keyCloseParen => 'Cerrar paréntesis';

  @override
  String get keyPi => 'Pi';

  @override
  String get keyEuler => 'Constante de Euler';

  @override
  String get keySin => 'Seno';

  @override
  String get keyCos => 'Coseno';

  @override
  String get keyTan => 'Tangente';

  @override
  String get keySqrt => 'Raíz cuadrada';

  @override
  String get keyLn => 'Logaritmo natural';

  @override
  String get keyLog => 'Logaritmo base diez';

  @override
  String get keyPower => 'Potencia';

  @override
  String get keyFactorial => 'Factorial';

  @override
  String get keyInverseToggle => 'Funciones inversas';

  @override
  String get keyAsin => 'Arcoseno';

  @override
  String get keyAcos => 'Arcocoseno';

  @override
  String get keyAtan => 'Arcotangente';

  @override
  String get keySquare => 'Al cuadrado';

  @override
  String get keyExpE => 'Exponencial base e';

  @override
  String get keyPow10 => 'Diez elevado a x';

  @override
  String get historyTitle => 'Historial';

  @override
  String get historyClearTooltip => 'Vaciar historial';

  @override
  String get historySearchHint => 'Buscar expresión, resultado o nota...';

  @override
  String get historyClearSearchTooltip => 'Limpiar búsqueda';

  @override
  String get historyLoadError => 'No se pudo cargar el historial local.';

  @override
  String get historyLoadErrorShort => 'No se pudo cargar el historial';

  @override
  String get historyLoading => 'Cargando historial…';

  @override
  String get historyQuickEmpty => 'Tus cálculos recientes aparecerán aquí';

  @override
  String get historyEmpty => 'Aún no hay cálculos guardados';

  @override
  String historyNoMatches(String query) {
    return 'Sin coincidencias para \"$query\"';
  }

  @override
  String get historyClearDialogTitle => 'Vaciar historial';

  @override
  String get historyClearDialogContent =>
      '¿Seguro que quieres eliminar todos los cálculos guardados?';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get historyClearConfirm => 'Vaciar';

  @override
  String get historyReuseExpressionTooltip => 'Reutilizar expresión completa';

  @override
  String get historyDeleteEntryTooltip => 'Eliminar entrada';

  @override
  String get catCoatBlackShort => 'Negro';

  @override
  String get catCoatBlackName => 'Gato negro';

  @override
  String get catCoatWhiteShort => 'Blanco';

  @override
  String get catCoatWhiteName => 'Gato blanco';

  @override
  String get catCoatOrangeShort => 'Naranja';

  @override
  String get catCoatOrangeName => 'Gato naranja';

  @override
  String get catCoatGrayShort => 'Gris';

  @override
  String get catCoatGrayName => 'Gato gris';

  @override
  String get catCoatSiameseShort => 'Siamés';

  @override
  String get catCoatSiameseName => 'Gato siamés';

  @override
  String get catCoatCalicoShort => 'Calicó';

  @override
  String get catCoatCalicoName => 'Gato calicó';

  @override
  String get catMoodHappy => 'Feliz';

  @override
  String get catMoodHappyDesc =>
      'Estado normal al calcular o cuando regresas a usar la app.';

  @override
  String get catMoodHappySemantic => 'feliz';

  @override
  String get catMoodConfused => 'Confundido';

  @override
  String get catMoodConfusedDesc =>
      'Aparece ante un error matemático (división entre cero o sintaxis).';

  @override
  String get catMoodConfusedSemantic => 'confundido por un error matemático';

  @override
  String get catMoodSleepy => 'Dormido';

  @override
  String get catMoodSleepyDesc =>
      'Se queda dormido tras 35 segundos sin actividad.';

  @override
  String get catMoodSleepySemantic => 'dormido por inactividad';

  @override
  String get catMoodSurprised => 'Sorprendido';

  @override
  String get catMoodSurprisedDesc =>
      'Reacciona cuando obtienes resultados de 1,000,000 o más.';

  @override
  String get catMoodSurprisedSemantic => 'sorprendido por un resultado grande';

  @override
  String get catMoodPlayful => 'Juguetón';

  @override
  String get catMoodPlayfulDesc =>
      'Se activa cuando tocas o acaricias al gato en pantalla.';

  @override
  String get catMoodPlayfulSemantic => 'juguetón';

  @override
  String get catAvatarPetHint => 'Toca para acariciar a la mascota';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsSectionConfig => 'Configuración';

  @override
  String get settingsSectionGuidesPrivacy => 'Guías y Privacidad';

  @override
  String get settingsCatTitle => 'Mascota y Color';

  @override
  String get settingsCatHiddenSubtitle => 'Oculta • Modo Profesional activo';

  @override
  String get settingsAppearanceTitle => 'Apariencia y Pantalla';

  @override
  String settingsThemeSummary(String theme) {
    return 'Tema $theme';
  }

  @override
  String get settingsScreenAwakeTag => 'Pantalla encendida';

  @override
  String get settingsPortraitOnlyTag => 'Solo vertical';

  @override
  String get settingsAudioTitle => 'Sonido y Vibración';

  @override
  String get settingsHapticsOn => 'Vibración activa';

  @override
  String get settingsHapticsOff => 'Sin vibración';

  @override
  String get settingsSoundOn => 'Sonidos activos';

  @override
  String get settingsSoundOff => 'Sin sonido';

  @override
  String get settingsCalculationTitle => 'Cálculo y Formato';

  @override
  String get settingsReplayOnboardingTitle => 'Ver guía de bienvenida';

  @override
  String get settingsReplayOnboardingSubtitle =>
      'Repasa el recorrido inicial de Catculadora';

  @override
  String get settingsReplayTourTitle => 'Ver recorrido de funciones';

  @override
  String get settingsReplayTourSubtitle =>
      'Muestra de nuevo las funciones sobre la calculadora';

  @override
  String get settingsMemoryGuideTitle => 'Guía interactiva de memoria';

  @override
  String get settingsMemoryGuideSubtitle =>
      'Aprende practicando cómo usar MC, MR, M+ y M−';

  @override
  String get settingsPrivacyTitle => 'Política de privacidad';

  @override
  String get settingsPrivacySubtitle => 'Se abre en el navegador externo';

  @override
  String get settingsPrivacyCopyFallback =>
      'No se pudo abrir el navegador. Enlace copiado al portapapeles.';

  @override
  String get settingsAboutTitle => 'Catculadora • Sin anuncios y Offline';

  @override
  String get settingsAboutSubtitle =>
      'Sin anuncios ni suscripciones. Cálculos 100 % offline con actualización Pro opcional de pago único.';

  @override
  String get catSettingsColorTitle => 'Color de tu gato';

  @override
  String get catSettingsHiddenStatus => 'Oculta (Modo Profesional activo)';

  @override
  String catSettingsSelectedStatus(String catName) {
    return '$catName seleccionado';
  }

  @override
  String get catSettingsProModeTitle => 'Modo Profesional';

  @override
  String get catSettingsProModeSubtitle =>
      'Oculta la mascota y las decoraciones kawaii para una interfaz completamente sobria';

  @override
  String get catSettingsMoodsSectionTitle => 'Estados de tu gato';

  @override
  String get catSettingsReactiveMoodsTitle => 'Estados reactivos';

  @override
  String catSettingsReactiveAllOn(int count, int total) {
    return 'Todos activos ($count de $total) • Desactívalos juntos o uno por uno';
  }

  @override
  String get catSettingsReactiveAllOff =>
      'Todos desactivados • El gato permanece en estado Feliz';

  @override
  String catSettingsReactivePartial(int count, int total) {
    return '$count de $total activos';
  }

  @override
  String get catSettingsBaseBadge => 'Base';

  @override
  String get appearanceThemeTitle => 'Tema de la aplicación';

  @override
  String get appearanceThemeSubtitle =>
      'Elige entre modo claro, oscuro o seguir el tema y la paleta de colores del sistema';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get appearanceLanguageTitle => 'Idioma';

  @override
  String get appearanceLanguageSubtitle =>
      'Sigue el idioma del sistema o elige uno manualmente';

  @override
  String get languageSystem => 'Sistema';

  @override
  String get appearanceKeepScreenOnTitle => 'Mantener pantalla encendida';

  @override
  String get appearanceKeepScreenOnSubtitle =>
      'Evita que la pantalla se apague mientras usas la calculadora';

  @override
  String get appearanceAllowRotationTitle => 'Permitir girar la pantalla';

  @override
  String get appearanceAllowRotationSubtitle =>
      'Actívalo para rotar a modo horizontal o desactívalo para fijar en vertical';

  @override
  String get audioHapticsTitle => 'Respuesta háptica';

  @override
  String get audioHapticsSubtitle =>
      'Vibración táctil suave al pulsar teclas y controles';

  @override
  String get audioSoundTitle => 'Sonido de teclas';

  @override
  String get audioSoundSubtitle =>
      'Efectos suaves al pulsar teclas sin interrumpir tu música';

  @override
  String get audioCatSoundTitle => 'Sonido del gato';

  @override
  String get audioCatSoundSubtitle =>
      'Sonido suave al tocar o acariciar al gato en pantalla';

  @override
  String get calcAngleUnitTitle => 'Unidad angular por defecto';

  @override
  String get calcAngleUnitSubtitle =>
      'Se aplica a funciones trigonométricas (sin, cos, tan) al iniciar';

  @override
  String get calcAngleDegrees => 'Grados (DEG)';

  @override
  String get calcAngleRadians => 'Radianes (RAD)';

  @override
  String get calcNumberFormatTitle => 'Separador de miles y decimal';

  @override
  String get groupingCommaDotDesc => 'Coma miles · punto decimal';

  @override
  String get groupingDotCommaDesc => 'Punto miles · coma decimal';

  @override
  String get groupingSpaceDotDesc => 'Espacio miles · punto decimal';

  @override
  String get groupingSpaceCommaDesc => 'Espacio miles · coma decimal';

  @override
  String get groupingNoneDesc => 'Sin separador de miles';

  @override
  String get onboardingSkip => 'Omitir';

  @override
  String get onboardingClose => 'Cerrar';

  @override
  String get onboardingBack => 'Atrás';

  @override
  String get onboardingNext => 'Siguiente';

  @override
  String get onboardingDone => 'Listo';

  @override
  String get onboardingStart => 'Empezar a calcular';

  @override
  String get onboardingStepWelcomeTitle => '¡Bienvenido a Catculadora!';

  @override
  String get onboardingStepWelcomeSubtitle =>
      'Tu calculadora exacta, sin anuncios y de cálculo 100 % offline, acompañada por un gato interactivo que reacciona a tus resultados.';

  @override
  String get onboardingStepFeaturesTitle => 'Precisión y orden en cada cálculo';

  @override
  String get onboardingStepFeaturesSubtitle =>
      'Alterna entre modo Básico y Científico, usa teclas de memoria y recupera tus operaciones en el historial local.';

  @override
  String get onboardingStepPersonalizeTitle => 'Hazla tuya';

  @override
  String get onboardingStepPersonalizeSubtitle =>
      'Ajusta tu tema favorito, los sonidos o el Modo Profesional. Todo está incluido y podrás cambiarlo cuando quieras en Ajustes.';

  @override
  String get onboardingPetHint => 'Toca al gato para saludar';

  @override
  String get onboardingBadgeOffline => '100 % Offline';

  @override
  String get onboardingBadgeFree => 'Sin anuncios';

  @override
  String get onboardingPreviewModes => 'Básica • Científica';

  @override
  String get onboardingPreviewNoteSample => 'Ejemplo exacto';

  @override
  String get onboardingCapScientificTitle => 'Modo Científico';

  @override
  String get onboardingCapScientificDetail =>
      'Trigonometría, logaritmos, potencias y factoriales.';

  @override
  String get onboardingCapMemoryTitle => 'Memoria rápida';

  @override
  String get onboardingCapMemoryDetail =>
      'Teclas MC, MR, M+ y M− siempre visibles.';

  @override
  String get onboardingCapHistoryTitle => 'Historial con búsqueda';

  @override
  String get onboardingCapHistoryDetail =>
      'Guarda tus cálculos localmente, añade notas y búscalos al instante.';

  @override
  String get onboardingChooseCat => 'Elige tu gato';

  @override
  String get onboardingKeySoundsTitle => 'Sonidos de teclas';

  @override
  String get onboardingKeySoundsSubtitle =>
      'Tonos suaves 100 % offline al pulsar';

  @override
  String tourQuickGuideProgress(int current, int total) {
    return 'Guía rápida • $current de $total';
  }

  @override
  String get tourTryMemoryGuide => 'Probar guía interactiva';

  @override
  String get tourGotIt => '¡Entendido!';

  @override
  String get tourCatTitle => 'Tu gato interactivo';

  @override
  String get tourCatDesc =>
      'Tócalo cuando quieras para acariciarlo. También reacciona a tus resultados grandes, errores e inactividad.';

  @override
  String get tourModeTitle => 'Modo Básico y Científico';

  @override
  String get tourModeDesc =>
      'Toca aquí para alternar al instante entre la calculadora básica y las funciones científicas (sin, cos, √, xʸ, !).';

  @override
  String get tourDisplayTitle => 'Resultado en vivo, copia y notas';

  @override
  String get tourDisplayDesc =>
      'Mira la vista previa mientras escribes, mantén presionado para copiar el resultado o toca el ícono de nota tras pulsar = para etiquetar el cálculo y buscarlo en el Historial.';

  @override
  String get tourMemoryTitle => 'Barra de memoria';

  @override
  String get tourMemoryDesc =>
      'Usa M+ y M− para acumular valores, MR para recuperar el número guardado y MC para limpiar la memoria.';

  @override
  String get tourActionsTitle => 'Historial y Ajustes';

  @override
  String get tourActionsDesc =>
      'Abre tu Historial local para buscar y reutilizar cálculos, o entra a Ajustes para personalizar tema, gato, sonido y formato numérico.';

  @override
  String get memoryGuideTitle => 'Guía de memoria';

  @override
  String get memoryGuideModeGuide => 'Guía';

  @override
  String get memoryGuideModeFree => 'Libre';

  @override
  String memoryGuideStepProgress(int current, int total) {
    return 'Paso $current de $total';
  }

  @override
  String get memoryGuideNextStep => 'Siguiente paso';

  @override
  String get memoryGuideSeeSummary => 'Ver resumen';

  @override
  String get memoryGuideOnScreen => 'En pantalla';

  @override
  String get memoryGuideChooseNumber => 'Elige un número en pantalla';

  @override
  String get memoryGuideClearZero => 'Limpiar (0)';

  @override
  String get memoryGuideTapLabel => 'Toca';

  @override
  String get memoryGuideFreeIntro =>
      'Prueba libremente: cambia el número en pantalla y toca M+, M−, MR o MC.';

  @override
  String memoryGuideWrongKeyHint(
    String actionLabel,
    String actionTitle,
    String expectedLabel,
  ) {
    return 'Esa es $actionLabel ($actionTitle). En este paso prueba pulsar $expectedLabel.';
  }

  @override
  String memoryGuideFreeAddFeedback(int screenValue, int memoryValue) {
    return 'M+ sumó $screenValue → Memoria ahora vale $memoryValue.';
  }

  @override
  String memoryGuideFreeSubFeedback(int screenValue, int memoryValue) {
    return 'M− restó $screenValue → Memoria ahora vale $memoryValue.';
  }

  @override
  String memoryGuideFreeRecallFeedback(int memoryValue) {
    return 'MR recuperó $memoryValue y lo puso en pantalla.';
  }

  @override
  String get memoryGuideFreeClearFeedback => 'MC limpió la memoria a 0.';

  @override
  String get memoryGuideDoneTitle => '¡Ya dominas la memoria!';

  @override
  String get memoryGuideDoneBody =>
      'Ahora puedes acumular subtotales, restar descuentos y recuperar resultados en cualquier momento desde la barra superior del teclado.';

  @override
  String get memoryGuideDoneBack => 'Volver';

  @override
  String get memoryGuideDonePractice => 'Practicar libremente';

  @override
  String get memoryGuideDoneRestart => 'Repetir guía';

  @override
  String get memoryGuideCheatSheetTitle => 'Resumen rápido';

  @override
  String get memoryGuideCheatAdd =>
      'Suma el valor actual en pantalla a la memoria.';

  @override
  String get memoryGuideCheatSub =>
      'Resta el valor actual en pantalla de la memoria.';

  @override
  String get memoryGuideCheatRecall =>
      'Inserta el valor guardado en memoria en tu cálculo.';

  @override
  String get memoryGuideCheatClear => 'Borra la memoria y la reinicia a 0.';

  @override
  String get memoryGuideStep1Title => 'Guarda un valor con M+';

  @override
  String get memoryGuideStep1Instruction =>
      'Imagina que tienes un gasto de 100 en pantalla. Pulsa M+ para sumarlo y guardarlo en la memoria.';

  @override
  String get memoryGuideStep1Feedback => '¡Listo! La memoria ahora guarda 100.';

  @override
  String get memoryGuideStep2Title => 'Acumula otro gasto con M+';

  @override
  String get memoryGuideStep2Instruction =>
      'Ahora calculaste otro gasto de 25. Pulsa M+ de nuevo para acumularlo sin perder los 100 anteriores (100 + 25).';

  @override
  String get memoryGuideStep2Feedback =>
      '¡Genial! La memoria acumuló 125 automáticamente.';

  @override
  String get memoryGuideStep3Title => 'Resta un descuento con M−';

  @override
  String get memoryGuideStep3Instruction =>
      'Recibiste un descuento de 15. Pulsa M− para restarlo directamente del total guardado (125 − 15).';

  @override
  String get memoryGuideStep3Feedback => '¡Exacto! La memoria quedó en 110.';

  @override
  String get memoryGuideStep4Title => 'Recupera tu total con MR';

  @override
  String get memoryGuideStep4Instruction =>
      'Aunque limpies la pantalla (0), tu total sigue guardado. Pulsa MR para traer 110 de vuelta a la pantalla.';

  @override
  String get memoryGuideStep4Feedback =>
      '¡Perfecto! MR trajo 110 a la pantalla para seguir calculando.';

  @override
  String get memoryGuideStep5Title => 'Limpia la memoria con MC';

  @override
  String get memoryGuideStep5Instruction =>
      'Cuando termines tu cuenta, pulsa MC para vaciar la memoria y dejarla lista en 0.';

  @override
  String get memoryGuideStep5Feedback => '¡Completado! La memoria volvió a 0.';

  @override
  String get proBadge => 'PRO';

  @override
  String get proScreenTitle => 'Catculadora Pro';

  @override
  String get proHeroSubtitle =>
      'Un solo pago para siempre. Sin anuncios, sin suscripciones y funciona 100 % offline una vez desbloqueado.';

  @override
  String get proActiveBannerTitle => '¡Catculadora Pro activo!';

  @override
  String get proActiveBannerSubtitle =>
      'Tienes todas las funciones Pro desbloqueadas para siempre. ¡Gracias por apoyar el proyecto!';

  @override
  String proBuyButtonWithPrice(String price) {
    return 'Desbloquear Pro • $price';
  }

  @override
  String get proBuyButtonDefault => 'Desbloquear Catculadora Pro (pago único)';

  @override
  String get proRestoreButton => 'Restaurar compras';

  @override
  String get proOneTimeNote =>
      'Pago único mediante Google Play • Sin suscripciones ni cargos recurrentes.';

  @override
  String get proStoreUnavailable =>
      'Google Play no está disponible en este momento. Conéctate a internet para comprar o restaurar.';

  @override
  String get proProductNotFound =>
      'El producto Catculadora Pro aún no está publicado en Google Play Console.';

  @override
  String get proPurchasePending =>
      'Tu compra está pendiente de confirmación en Google Play.';

  @override
  String get proPurchaseCancelled => 'Compra cancelada.';

  @override
  String get proPurchaseError =>
      'No se pudo completar la compra. Inténtalo de nuevo.';

  @override
  String get proPurchaseUnlocked => '¡Listo! Catculadora Pro desbloqueado.';

  @override
  String get proNothingToRestore =>
      'No se encontraron compras previas de Catculadora Pro en esta cuenta de Google Play.';

  @override
  String get proVerificationFailed =>
      'No se pudo verificar tu compra con Google Play. Comprueba tu cuenta e inténtalo de nuevo.';

  @override
  String get proFeatureCoatsTitle => '5 pelajes extra de gato';

  @override
  String get proFeatureCoatsDesc =>
      'Desbloquea Blanco, Naranja, Gris, Siamés y Calicó además del Gato negro.';

  @override
  String get proFeatureMoodsTitle => 'Control de estados del gato';

  @override
  String get proFeatureMoodsDesc =>
      'Activa o desactiva cada estado reactivo individualmente o todos juntos.';

  @override
  String get proFeatureSoundsTitle => 'Sonidos personalizables de teclas';

  @override
  String get proFeatureSoundsDesc =>
      'Cambia el sonido de las teclas entre Clásico, Suave, Mecánico y Marimba.';

  @override
  String get proFeatureFormattingTitle => '5 estilos de formato numérico';

  @override
  String get proFeatureFormattingDesc =>
      'Personaliza separadores de miles y decimales (1,234.56, 1.234,56, 1 234.56 y más).';

  @override
  String get proFeatureScreenAwakeTitle => 'Mantener pantalla encendida';

  @override
  String get proFeatureScreenAwakeDesc =>
      'Evita que la pantalla se apague durante sesiones largas de cálculo.';

  @override
  String get settingsProCardTitle => 'Catculadora Pro';

  @override
  String get settingsProCardActiveSubtitle =>
      'Desbloqueado • Todas las funciones Pro activas';

  @override
  String get settingsProCardLockedSubtitle =>
      'Pago único • 5 pelajes extra, sonidos, estados, formatos y pantalla encendida';

  @override
  String get audioKeySoundStyleTitle => 'Sonido de las teclas';

  @override
  String get audioKeySoundStyleSubtitle =>
      'Elige el estilo de clic 100 % offline (Clásico gratis; más estilos en Pro)';

  @override
  String get keySoundClassic => 'Clásico';

  @override
  String get keySoundSoft => 'Suave';

  @override
  String get keySoundMechanical => 'Mecánico';

  @override
  String get keySoundMarimba => 'Marimba';

  @override
  String proPreviewCatTitle(String coat) {
    return 'Vista previa: $coat';
  }

  @override
  String proPreviewSoundTitle(String style) {
    return 'Muestra de sonido: $style';
  }

  @override
  String get proPreviewFormatTitle => 'Vista previa de formato';

  @override
  String get proPreviewUnlockButton => 'Desbloquear con Pro';

  @override
  String get noteAddTooltip => 'Añadir nota';

  @override
  String get noteEditTooltip => 'Editar nota';

  @override
  String get noteDialogAddTitle => 'Añadir nota';

  @override
  String get noteDialogEditTitle => 'Editar nota';

  @override
  String get noteFieldHint => 'Ej. Renta, súper, descuento...';

  @override
  String get noteSaveError => 'No se pudo guardar la nota.';

  @override
  String get noteSaveButton => 'Guardar';

  @override
  String get noteRemoveButton => 'Quitar';
}
