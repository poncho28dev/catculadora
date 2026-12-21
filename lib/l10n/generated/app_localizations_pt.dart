// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Catculadora';

  @override
  String get navCalculator => 'Calculadora';

  @override
  String get navHistory => 'Histórico';

  @override
  String get navSettings => 'Ajustes';

  @override
  String get historyTooltip => 'Histórico de cálculos';

  @override
  String get modeBasic => 'Básica';

  @override
  String get modeScientific => 'Científica';

  @override
  String get switchToScientific => 'Mudar para modo científico';

  @override
  String get switchToBasic => 'Mudar para modo básico';

  @override
  String copiedValue(String value) {
    return 'Copiado: $value';
  }

  @override
  String semanticsError(String message) {
    return 'Erro: $message';
  }

  @override
  String semanticsDisplayResult(String value) {
    return 'Resultado na tela: $value';
  }

  @override
  String get semanticsCopyHint =>
      'Mantenha pressionado para copiar o resultado';

  @override
  String get semanticsMemoryActive => 'Memória ativa';

  @override
  String get semanticsProLocked => 'Requer Catculadora Pro';

  @override
  String get semanticsProUnlocked => 'Desbloqueado';

  @override
  String get historyReuseResultHint => 'Toque para reutilizar o resultado';

  @override
  String get mathErrorDivisionByZero => 'Não é possível dividir por 0';

  @override
  String get mathErrorDomain => 'Fora do domínio matemático';

  @override
  String get mathErrorOverflow => 'Número grande demais';

  @override
  String get mathErrorUnbalancedParentheses => 'Parênteses não fechados';

  @override
  String get mathErrorSyntax => 'Expressão incompleta';

  @override
  String get keyClearAll => 'Limpar tudo';

  @override
  String get keyParenthesis => 'Parênteses';

  @override
  String get keyPercent => 'Porcentagem';

  @override
  String get keyDivide => 'Dividir';

  @override
  String get keyMultiply => 'Multiplicar';

  @override
  String get keySubtract => 'Subtrair';

  @override
  String get keyAdd => 'Somar';

  @override
  String get keyDecimal => 'Ponto decimal';

  @override
  String get keyBackspaceLabel => 'Apagar';

  @override
  String get keyBackspaceSemantic => 'Apagar último';

  @override
  String get keyEquals => 'Igual';

  @override
  String get keyMemoryClear => 'Limpar memória';

  @override
  String get keyMemoryRecall => 'Recuperar memória';

  @override
  String get keyMemoryAdd => 'Somar à memória';

  @override
  String get keyMemorySubtract => 'Subtrair da memória';

  @override
  String get keyAngleDegToRad => 'Modo graus, toque para mudar para radianos';

  @override
  String get keyAngleRadToDeg => 'Modo radianos, toque para mudar para graus';

  @override
  String get keyOpenParen => 'Abrir parêntese';

  @override
  String get keyCloseParen => 'Fechar parêntese';

  @override
  String get keyPi => 'Pi';

  @override
  String get keyEuler => 'Constante de Euler';

  @override
  String get keySin => 'Seno';

  @override
  String get keyCos => 'Cosseno';

  @override
  String get keyTan => 'Tangente';

  @override
  String get keySqrt => 'Raiz quadrada';

  @override
  String get keyLn => 'Logaritmo natural';

  @override
  String get keyLog => 'Logaritmo base dez';

  @override
  String get keyPower => 'Potência';

  @override
  String get keyFactorial => 'Fatorial';

  @override
  String get keyInverseToggle => 'Funções inversas';

  @override
  String get keyAsin => 'Arco seno';

  @override
  String get keyAcos => 'Arco cosseno';

  @override
  String get keyAtan => 'Arco tangente';

  @override
  String get keySquare => 'Ao quadrado';

  @override
  String get keyExpE => 'Exponencial base e';

  @override
  String get keyPow10 => 'Dez elevado a x';

  @override
  String get historyTitle => 'Histórico';

  @override
  String get historyClearTooltip => 'Limpar histórico';

  @override
  String get historySearchHint => 'Buscar expressão, resultado ou nota...';

  @override
  String get historyClearSearchTooltip => 'Limpar busca';

  @override
  String get historyLoadError => 'Não foi possível carregar o histórico local.';

  @override
  String get historyLoadErrorShort => 'Não foi possível carregar o histórico';

  @override
  String get historyLoading => 'Carregando histórico…';

  @override
  String get historyQuickEmpty => 'Seus cálculos recentes aparecerão aqui';

  @override
  String get historyEmpty => 'Ainda não há cálculos salvos';

  @override
  String historyNoMatches(String query) {
    return 'Sem resultados para \"$query\"';
  }

  @override
  String get historyClearDialogTitle => 'Limpar histórico';

  @override
  String get historyClearDialogContent =>
      'Tem certeza de que deseja apagar todos os cálculos salvos?';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get historyClearConfirm => 'Limpar';

  @override
  String get historyReuseExpressionTooltip => 'Reutilizar expressão completa';

  @override
  String get historyDeleteEntryTooltip => 'Excluir entrada';

  @override
  String get catCoatBlackShort => 'Preto';

  @override
  String get catCoatBlackName => 'Gato preto';

  @override
  String get catCoatWhiteShort => 'Branco';

  @override
  String get catCoatWhiteName => 'Gato branco';

  @override
  String get catCoatOrangeShort => 'Laranja';

  @override
  String get catCoatOrangeName => 'Gato laranja';

  @override
  String get catCoatGrayShort => 'Cinza';

  @override
  String get catCoatGrayName => 'Gato cinza';

  @override
  String get catCoatSiameseShort => 'Siamês';

  @override
  String get catCoatSiameseName => 'Gato siamês';

  @override
  String get catCoatCalicoShort => 'Tricolor';

  @override
  String get catCoatCalicoName => 'Gato tricolor';

  @override
  String get catMoodHappy => 'Feliz';

  @override
  String get catMoodHappyDesc =>
      'Estado normal ao calcular ou ao voltar para o app.';

  @override
  String get catMoodHappySemantic => 'feliz';

  @override
  String get catMoodConfused => 'Confuso';

  @override
  String get catMoodConfusedDesc =>
      'Aparece em erros matemáticos (divisão por zero ou sintaxe).';

  @override
  String get catMoodConfusedSemantic => 'confuso por um erro matemático';

  @override
  String get catMoodSleepy => 'Sonolento';

  @override
  String get catMoodSleepyDesc => 'Adormece após 35 segundos sem atividade.';

  @override
  String get catMoodSleepySemantic => 'dormindo por inatividade';

  @override
  String get catMoodSurprised => 'Surpreso';

  @override
  String get catMoodSurprisedDesc =>
      'Reage quando você obtém resultados de 1.000.000 ou mais.';

  @override
  String get catMoodSurprisedSemantic => 'surpreso com um resultado grande';

  @override
  String get catMoodPlayful => 'Brincalhão';

  @override
  String get catMoodPlayfulDesc =>
      'Ativa quando você toca ou faz carinho no gato na tela.';

  @override
  String get catMoodPlayfulSemantic => 'brincalhão';

  @override
  String get catAvatarPetHint => 'Toque para fazer carinho no gato';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsSectionConfig => 'Configuração';

  @override
  String get settingsSectionGuidesPrivacy => 'Guias e Privacidade';

  @override
  String get settingsCatTitle => 'Mascote e Cor';

  @override
  String get settingsCatHiddenSubtitle => 'Oculta • Modo Profissional ativo';

  @override
  String get settingsAppearanceTitle => 'Aparência e Tela';

  @override
  String settingsThemeSummary(String theme) {
    return 'Tema $theme';
  }

  @override
  String get settingsScreenAwakeTag => 'Tela acesa';

  @override
  String get settingsPortraitOnlyTag => 'Somente vertical';

  @override
  String get settingsAudioTitle => 'Som e Vibração';

  @override
  String get settingsHapticsOn => 'Vibração ativa';

  @override
  String get settingsHapticsOff => 'Sem vibração';

  @override
  String get settingsSoundOn => 'Sons ativos';

  @override
  String get settingsSoundOff => 'Sem som';

  @override
  String get settingsCalculationTitle => 'Cálculo e Formato';

  @override
  String get settingsReplayOnboardingTitle => 'Ver guia de boas-vindas';

  @override
  String get settingsReplayOnboardingSubtitle =>
      'Reveja a apresentação inicial da Catculadora';

  @override
  String get settingsReplayTourTitle => 'Ver tour de funções';

  @override
  String get settingsReplayTourSubtitle =>
      'Mostra novamente os destaques sobre a calculadora';

  @override
  String get settingsMemoryGuideTitle => 'Guia interativo de memória';

  @override
  String get settingsMemoryGuideSubtitle =>
      'Aprenda praticando como usar MC, MR, M+ e M−';

  @override
  String get settingsPrivacyTitle => 'Política de privacidade';

  @override
  String get settingsPrivacySubtitle => 'Abre no navegador externo';

  @override
  String get settingsPrivacyCopyFallback =>
      'Não foi possível abrir o navegador. Link copiado.';

  @override
  String get settingsAboutTitle => 'Catculadora • Sem anúncios e Offline';

  @override
  String get settingsAboutSubtitle =>
      'Sem anúncios nem assinaturas. Cálculos 100% offline com upgrade Pro opcional de pagamento único.';

  @override
  String get catSettingsColorTitle => 'Cor do seu gato';

  @override
  String get catSettingsHiddenStatus => 'Oculta (Modo Profissional ativo)';

  @override
  String catSettingsSelectedStatus(String catName) {
    return '$catName selecionado';
  }

  @override
  String get catSettingsProModeTitle => 'Modo Profissional';

  @override
  String get catSettingsProModeSubtitle =>
      'Oculta o gato e os detalhes kawaii para um visual totalmente sóbrio';

  @override
  String get catSettingsMoodsSectionTitle => 'Estados do seu gato';

  @override
  String get catSettingsReactiveMoodsTitle => 'Estados reativos';

  @override
  String catSettingsReactiveAllOn(int count, int total) {
    return 'Todos ativos ($count de $total) • Desative juntos ou um por um';
  }

  @override
  String get catSettingsReactiveAllOff =>
      'Todos desativados • O gato permanece no estado Feliz';

  @override
  String catSettingsReactivePartial(int count, int total) {
    return '$count de $total ativos';
  }

  @override
  String get catSettingsBaseBadge => 'Base';

  @override
  String get appearanceThemeTitle => 'Tema do aplicativo';

  @override
  String get appearanceThemeSubtitle =>
      'Escolha claro, escuro ou siga o tema e a paleta de cores do sistema';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get appearanceLanguageTitle => 'Idioma';

  @override
  String get appearanceLanguageSubtitle =>
      'Siga o idioma do sistema ou escolha manualmente';

  @override
  String get languageSystem => 'Sistema';

  @override
  String get appearanceKeepScreenOnTitle => 'Manter tela acesa';

  @override
  String get appearanceKeepScreenOnSubtitle =>
      'Evita que a tela se apague enquanto você usa a calculadora';

  @override
  String get appearanceAllowRotationTitle => 'Permitir girar a tela';

  @override
  String get appearanceAllowRotationSubtitle =>
      'Ative para girar para horizontal ou desative para fixar na vertical';

  @override
  String get audioHapticsTitle => 'Resposta tátil';

  @override
  String get audioHapticsSubtitle =>
      'Vibração suave ao tocar teclas e controles';

  @override
  String get audioSoundTitle => 'Som das teclas';

  @override
  String get audioSoundSubtitle =>
      'Efeitos suaves ao tocar nas teclas sem pausar sua música';

  @override
  String get audioCatSoundTitle => 'Som do gato';

  @override
  String get audioCatSoundSubtitle =>
      'Som suave ao tocar ou fazer carinho no gato na tela';

  @override
  String get calcAngleUnitTitle => 'Unidade angular padrão';

  @override
  String get calcAngleUnitSubtitle =>
      'Aplicada às funções trigonométricas (sin, cos, tan) ao iniciar';

  @override
  String get calcAngleDegrees => 'Graus (DEG)';

  @override
  String get calcAngleRadians => 'Radianos (RAD)';

  @override
  String get calcNumberFormatTitle => 'Separador de milhar e decimal';

  @override
  String get groupingCommaDotDesc => 'Vírgula milhar · ponto decimal';

  @override
  String get groupingDotCommaDesc => 'Ponto milhar · vírgula decimal';

  @override
  String get groupingSpaceDotDesc => 'Espaço milhar · ponto decimal';

  @override
  String get groupingSpaceCommaDesc => 'Espaço milhar · vírgula decimal';

  @override
  String get groupingNoneDesc => 'Sem separador de milhar';

  @override
  String get onboardingSkip => 'Pular';

  @override
  String get onboardingClose => 'Fechar';

  @override
  String get onboardingBack => 'Voltar';

  @override
  String get onboardingNext => 'Próximo';

  @override
  String get onboardingDone => 'Pronto';

  @override
  String get onboardingStart => 'Começar a calcular';

  @override
  String get onboardingStepWelcomeTitle => 'Bem-vindo à Catculadora!';

  @override
  String get onboardingStepWelcomeSubtitle =>
      'Sua calculadora exata, sem anúncios e 100% offline nos cálculos, acompanhada por um gato interativo que reage aos seus resultados.';

  @override
  String get onboardingStepFeaturesTitle => 'Precisão e ordem em cada cálculo';

  @override
  String get onboardingStepFeaturesSubtitle =>
      'Alterne entre modo Básico e Científico, use teclas de memória e recupere operações no histórico local.';

  @override
  String get onboardingStepPersonalizeTitle => 'Deixe com a sua cara';

  @override
  String get onboardingStepPersonalizeSubtitle =>
      'Ajuste seu tema favorito, os sons ou o Modo Profissional. Tudo está incluído e pode ser alterado nos Ajustes.';

  @override
  String get onboardingPetHint => 'Toque no gato para cumprimentar';

  @override
  String get onboardingBadgeOffline => '100% Offline';

  @override
  String get onboardingBadgeFree => 'Sem anúncios';

  @override
  String get onboardingPreviewModes => 'Básica • Científica';

  @override
  String get onboardingPreviewNoteSample => 'Exemplo exato';

  @override
  String get onboardingCapScientificTitle => 'Modo Científico';

  @override
  String get onboardingCapScientificDetail =>
      'Trigonometria, logaritmos, potências e fatoriais.';

  @override
  String get onboardingCapMemoryTitle => 'Memória rápida';

  @override
  String get onboardingCapMemoryDetail =>
      'Teclas MC, MR, M+ e M− sempre visíveis.';

  @override
  String get onboardingCapHistoryTitle => 'Histórico com busca';

  @override
  String get onboardingCapHistoryDetail =>
      'Salva seus cálculos localmente, permite adicionar notas e buscá-los na hora.';

  @override
  String get onboardingChooseCat => 'Escolha seu gato';

  @override
  String get onboardingKeySoundsTitle => 'Sons das teclas';

  @override
  String get onboardingKeySoundsSubtitle => 'Tons suaves 100% offline ao tocar';

  @override
  String tourQuickGuideProgress(int current, int total) {
    return 'Guia rápido • $current de $total';
  }

  @override
  String get tourTryMemoryGuide => 'Testar guia interativo';

  @override
  String get tourGotIt => 'Entendi!';

  @override
  String get tourCatTitle => 'Seu gato interativo';

  @override
  String get tourCatDesc =>
      'Toque quando quiser para fazer carinho. Ele também reage a resultados grandes, erros e inatividade.';

  @override
  String get tourModeTitle => 'Modo Básico e Científico';

  @override
  String get tourModeDesc =>
      'Toque aqui para alternar na hora entre a calculadora básica e as funções científicas (sin, cos, √, xʸ, !).';

  @override
  String get tourDisplayTitle => 'Resultado ao vivo, cópia e notas';

  @override
  String get tourDisplayDesc =>
      'Veja a prévia enquanto digita, mantenha pressionado para copiar o resultado ou toque no ícone de nota após pulsar = para etiquetar e buscar no Histórico.';

  @override
  String get tourMemoryTitle => 'Barra de memória';

  @override
  String get tourMemoryDesc =>
      'Use M+ e M− para acumular valores, MR para recuperar o número salvo e MC para limpar a memória.';

  @override
  String get tourActionsTitle => 'Histórico e Ajustes';

  @override
  String get tourActionsDesc =>
      'Abra seu Histórico local para buscar e reutilizar cálculos, ou entre nos Ajustes para personalizar tema, gato, som e formato numérico.';

  @override
  String get memoryGuideTitle => 'Guia de memória';

  @override
  String get memoryGuideModeGuide => 'Guia';

  @override
  String get memoryGuideModeFree => 'Livre';

  @override
  String memoryGuideStepProgress(int current, int total) {
    return 'Passo $current de $total';
  }

  @override
  String get memoryGuideNextStep => 'Próximo passo';

  @override
  String get memoryGuideSeeSummary => 'Ver resumo';

  @override
  String get memoryGuideOnScreen => 'Na tela';

  @override
  String get memoryGuideChooseNumber => 'Escolha um número na tela';

  @override
  String get memoryGuideClearZero => 'Limpar (0)';

  @override
  String get memoryGuideTapLabel => 'Toque';

  @override
  String get memoryGuideFreeIntro =>
      'Pratique livremente: altere o número na tela e toque em M+, M−, MR ou MC.';

  @override
  String memoryGuideWrongKeyHint(
    String actionLabel,
    String actionTitle,
    String expectedLabel,
  ) {
    return 'Essa é $actionLabel ($actionTitle). Neste passo, tente tocar em $expectedLabel.';
  }

  @override
  String memoryGuideFreeAddFeedback(int screenValue, int memoryValue) {
    return 'M+ somou $screenValue → Memória agora vale $memoryValue.';
  }

  @override
  String memoryGuideFreeSubFeedback(int screenValue, int memoryValue) {
    return 'M− subtraiu $screenValue → Memória agora vale $memoryValue.';
  }

  @override
  String memoryGuideFreeRecallFeedback(int memoryValue) {
    return 'MR recuperou $memoryValue e colocou na tela.';
  }

  @override
  String get memoryGuideFreeClearFeedback => 'MC limpou a memória para 0.';

  @override
  String get memoryGuideDoneTitle => 'Você dominou a memória!';

  @override
  String get memoryGuideDoneBody =>
      'Agora você pode acumular subtotais, subtrair descontos e recuperar resultados a qualquer momento na barra superior do teclado.';

  @override
  String get memoryGuideDoneBack => 'Voltar';

  @override
  String get memoryGuideDonePractice => 'Praticar livremente';

  @override
  String get memoryGuideDoneRestart => 'Repetir guia';

  @override
  String get memoryGuideCheatSheetTitle => 'Resumo rápido';

  @override
  String get memoryGuideCheatAdd => 'Soma o valor atual da tela à memória.';

  @override
  String get memoryGuideCheatSub => 'Subtrai o valor atual da tela da memória.';

  @override
  String get memoryGuideCheatRecall =>
      'Insere o valor salvo na memória no seu cálculo.';

  @override
  String get memoryGuideCheatClear => 'Apaga a memória e a reinicia em 0.';

  @override
  String get memoryGuideStep1Title => 'Salve um valor com M+';

  @override
  String get memoryGuideStep1Instruction =>
      'Imagine uma despesa de 100 na tela. Toque em M+ para somá-la e guardá-la na memória.';

  @override
  String get memoryGuideStep1Feedback => 'Pronto! A memória agora guarda 100.';

  @override
  String get memoryGuideStep2Title => 'Acumule outra despesa com M+';

  @override
  String get memoryGuideStep2Instruction =>
      'Agora você calculou outra despesa de 25. Toque em M+ novamente para acumular sem perder os 100 anteriores (100 + 25).';

  @override
  String get memoryGuideStep2Feedback =>
      'Ótimo! A memória acumulou 125 automaticamente.';

  @override
  String get memoryGuideStep3Title => 'Subtraia um desconto com M−';

  @override
  String get memoryGuideStep3Instruction =>
      'Você ganhou um desconto de 15. Toque em M− para subtrair diretamente do total salvo (125 − 15).';

  @override
  String get memoryGuideStep3Feedback => 'Exato! A memória ficou em 110.';

  @override
  String get memoryGuideStep4Title => 'Recupere seu total com MR';

  @override
  String get memoryGuideStep4Instruction =>
      'Mesmo limpando a tela (0), seu total continua salvo. Toque em MR para trazer 110 de volta à tela.';

  @override
  String get memoryGuideStep4Feedback =>
      'Perfeito! MR trouxe 110 de volta para continuar calculando.';

  @override
  String get memoryGuideStep5Title => 'Limpe a memória com MC';

  @override
  String get memoryGuideStep5Instruction =>
      'Quando terminar sua conta, toque em MC para esvaziar a memória e deixá-la pronta em 0.';

  @override
  String get memoryGuideStep5Feedback => 'Concluído! A memória voltou para 0.';

  @override
  String get proBadge => 'PRO';

  @override
  String get proScreenTitle => 'Catculadora Pro';

  @override
  String get proHeroSubtitle =>
      'Um único pagamento para sempre. Sem anúncios, sem assinaturas e funciona 100% offline após desbloquear.';

  @override
  String get proActiveBannerTitle => 'Catculadora Pro ativo!';

  @override
  String get proActiveBannerSubtitle =>
      'Todos os recursos Pro estão desbloqueados para sempre. Obrigado pelo apoio!';

  @override
  String proBuyButtonWithPrice(String price) {
    return 'Desbloquear Pro • $price';
  }

  @override
  String get proBuyButtonDefault =>
      'Desbloquear Catculadora Pro (pagamento único)';

  @override
  String get proRestoreButton => 'Restaurar compras';

  @override
  String get proOneTimeNote =>
      'Pagamento único via Google Play • Sem assinaturas nem cobranças recorrentes.';

  @override
  String get proStoreUnavailable =>
      'O Google Play não está disponível no momento. Conecte-se à internet para comprar ou restaurar.';

  @override
  String get proProductNotFound =>
      'O produto Catculadora Pro ainda não está publicado no Google Play Console.';

  @override
  String get proPurchasePending =>
      'Sua compra está aguardando confirmação no Google Play.';

  @override
  String get proPurchaseCancelled => 'Compra cancelada.';

  @override
  String get proPurchaseError =>
      'Não foi possível concluir a compra. Tente novamente.';

  @override
  String get proPurchaseUnlocked => 'Pronto! Catculadora Pro desbloqueado.';

  @override
  String get proNothingToRestore =>
      'Nenhuma compra anterior do Catculadora Pro foi encontrada nesta conta do Google Play.';

  @override
  String get proVerificationFailed =>
      'Não foi possível verificar sua compra com o Google Play. Verifique sua conta e tente novamente.';

  @override
  String get proFeatureCoatsTitle => '5 pelagens extras de gato';

  @override
  String get proFeatureCoatsDesc =>
      'Desbloqueie Branco, Laranja, Cinza, Siamês e Tricolor além do Gato preto.';

  @override
  String get proFeatureMoodsTitle => 'Controle dos estados do gato';

  @override
  String get proFeatureMoodsDesc =>
      'Ative ou desative cada estado reativo individualmente ou todos juntos.';

  @override
  String get proFeatureSoundsTitle => 'Sons personalizáveis das teclas';

  @override
  String get proFeatureSoundsDesc =>
      'Alterne o som das teclas entre Clássico, Suave, Mecânico e Marimba.';

  @override
  String get proFeatureFormattingTitle => '5 estilos de formato numérico';

  @override
  String get proFeatureFormattingDesc =>
      'Personalize separadores de milhar e decimal (1,234.56, 1.234,56, 1 234.56 e mais).';

  @override
  String get proFeatureScreenAwakeTitle => 'Manter tela acesa';

  @override
  String get proFeatureScreenAwakeDesc =>
      'Evita que a tela apague durante sessões longas de cálculo.';

  @override
  String get settingsProCardTitle => 'Catculadora Pro';

  @override
  String get settingsProCardActiveSubtitle =>
      'Desbloqueado • Todos os recursos Pro ativos';

  @override
  String get settingsProCardLockedSubtitle =>
      'Pagamento único • 5 pelagens extras, sons, estados, formatos e tela acesa';

  @override
  String get audioKeySoundStyleTitle => 'Som das teclas';

  @override
  String get audioKeySoundStyleSubtitle =>
      'Escolha o estilo de clique 100% offline (Clássico grátis; mais estilos no Pro)';

  @override
  String get keySoundClassic => 'Clássico';

  @override
  String get keySoundSoft => 'Suave';

  @override
  String get keySoundMechanical => 'Mecânico';

  @override
  String get keySoundMarimba => 'Marimba';

  @override
  String proPreviewCatTitle(String coat) {
    return 'Prévia: $coat';
  }

  @override
  String proPreviewSoundTitle(String style) {
    return 'Prévia do som: $style';
  }

  @override
  String get proPreviewFormatTitle => 'Prévia do formato';

  @override
  String get proPreviewUnlockButton => 'Desbloquear com Pro';

  @override
  String get noteAddTooltip => 'Adicionar nota';

  @override
  String get noteEditTooltip => 'Editar nota';

  @override
  String get noteDialogAddTitle => 'Adicionar nota';

  @override
  String get noteDialogEditTitle => 'Editar nota';

  @override
  String get noteFieldHint => 'Ex. Aluguel, mercado, desconto...';

  @override
  String get noteSaveError => 'Não foi possível salvar a nota.';

  @override
  String get noteSaveButton => 'Salvar';

  @override
  String get noteRemoveButton => 'Remover';
}
