// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'Catculadora';

  @override
  String get navCalculator => '電卓';

  @override
  String get navHistory => '履歴';

  @override
  String get navSettings => '設定';

  @override
  String get historyTooltip => '計算履歴';

  @override
  String get modeBasic => '基本';

  @override
  String get modeScientific => '関数';

  @override
  String get switchToScientific => '関数電卓モードに切り替え';

  @override
  String get switchToBasic => '基本モードに切り替え';

  @override
  String copiedValue(String value) {
    return 'コピーしました: $value';
  }

  @override
  String semanticsError(String message) {
    return 'エラー: $message';
  }

  @override
  String semanticsDisplayResult(String value) {
    return '画面の結果: $value';
  }

  @override
  String get semanticsCopyHint => '長押しで結果をコピー';

  @override
  String get semanticsMemoryActive => 'メモリ有効';

  @override
  String get semanticsProLocked => 'Catculadora Proが必要です';

  @override
  String get semanticsProUnlocked => 'ロック解除済み';

  @override
  String get historyReuseResultHint => 'タップして結果を再利用';

  @override
  String get mathErrorDivisionByZero => '0では割れません';

  @override
  String get mathErrorDomain => '定義域外の値です';

  @override
  String get mathErrorOverflow => '数値が大きすぎます';

  @override
  String get mathErrorUnbalancedParentheses => '括弧が閉じていません';

  @override
  String get mathErrorSyntax => '式が不完全です';

  @override
  String get keyClearAll => 'すべてクリア';

  @override
  String get keyParenthesis => '括弧';

  @override
  String get keyPercent => 'パーセント';

  @override
  String get keyDivide => '割る';

  @override
  String get keyMultiply => '掛ける';

  @override
  String get keySubtract => '引く';

  @override
  String get keyAdd => '足す';

  @override
  String get keyDecimal => '小数点';

  @override
  String get keyBackspaceLabel => '削除';

  @override
  String get keyBackspaceSemantic => '1文字削除';

  @override
  String get keyEquals => 'イコール';

  @override
  String get keyMemoryClear => 'メモリをクリア';

  @override
  String get keyMemoryRecall => 'メモリを呼び出す';

  @override
  String get keyMemoryAdd => 'メモリに加算';

  @override
  String get keyMemorySubtract => 'メモリから減算';

  @override
  String get keyAngleDegToRad => '度モード（タップでラジアンに切替）';

  @override
  String get keyAngleRadToDeg => 'ラジアンモード（タップで度に切替）';

  @override
  String get keyOpenParen => '左括弧';

  @override
  String get keyCloseParen => '右括弧';

  @override
  String get keyPi => '円周率';

  @override
  String get keyEuler => 'ネイピア数';

  @override
  String get keySin => 'サイン';

  @override
  String get keyCos => 'コサイン';

  @override
  String get keyTan => 'タンジェント';

  @override
  String get keySqrt => '平方根';

  @override
  String get keyLn => '自然対数';

  @override
  String get keyLog => '常用対数';

  @override
  String get keyPower => 'べき乗';

  @override
  String get keyFactorial => '階乗';

  @override
  String get keyInverseToggle => '逆関数';

  @override
  String get keyAsin => '逆正弦';

  @override
  String get keyAcos => '逆余弦';

  @override
  String get keyAtan => '逆正接';

  @override
  String get keySquare => '2乗';

  @override
  String get keyExpE => 'eのx乗';

  @override
  String get keyPow10 => '10のx乗';

  @override
  String get historyTitle => '履歴';

  @override
  String get historyClearTooltip => '履歴をすべて削除';

  @override
  String get historySearchHint => '式、結果、またはメモを検索...';

  @override
  String get historyClearSearchTooltip => '検索をクリア';

  @override
  String get historyLoadError => 'ローカル履歴を読み込めませんでした。';

  @override
  String get historyLoadErrorShort => '履歴を読み込めませんでした';

  @override
  String get historyLoading => '履歴を読み込み中…';

  @override
  String get historyQuickEmpty => '最近の計算がここに表示されます';

  @override
  String get historyEmpty => '保存された計算はまだありません';

  @override
  String historyNoMatches(String query) {
    return '「$query」に一致する結果はありません';
  }

  @override
  String get historyClearDialogTitle => '履歴を削除';

  @override
  String get historyClearDialogContent => '保存されたすべての計算履歴を削除してもよろしいですか？';

  @override
  String get commonCancel => 'キャンセル';

  @override
  String get historyClearConfirm => '削除';

  @override
  String get historyReuseExpressionTooltip => '式全体を再利用';

  @override
  String get historyDeleteEntryTooltip => '項目を削除';

  @override
  String get catCoatBlackShort => '黒';

  @override
  String get catCoatBlackName => '黒猫';

  @override
  String get catCoatWhiteShort => '白';

  @override
  String get catCoatWhiteName => '白猫';

  @override
  String get catCoatOrangeShort => '茶トラ';

  @override
  String get catCoatOrangeName => '茶トラ猫';

  @override
  String get catCoatGrayShort => 'グレー';

  @override
  String get catCoatGrayName => 'グレー猫';

  @override
  String get catCoatSiameseShort => 'シャム';

  @override
  String get catCoatSiameseName => 'シャム猫';

  @override
  String get catCoatCalicoShort => '三毛';

  @override
  String get catCoatCalicoName => '三毛猫';

  @override
  String get catMoodHappy => 'ごきげん';

  @override
  String get catMoodHappyDesc => '通常の計算時や戻ってきたときの落ち着いた表情です。';

  @override
  String get catMoodHappySemantic => 'ごきげん';

  @override
  String get catMoodConfused => 'びっくり困り顔';

  @override
  String get catMoodConfusedDesc => '0除算や構文エラーなどの計算エラー時に表示されます。';

  @override
  String get catMoodConfusedSemantic => '計算エラーで困っている';

  @override
  String get catMoodSleepy => 'うとうと';

  @override
  String get catMoodSleepyDesc => '35秒間操作がないと眠くなります。';

  @override
  String get catMoodSleepySemantic => '無操作で眠っている';

  @override
  String get catMoodSurprised => 'おどろき';

  @override
  String get catMoodSurprisedDesc => '1,000,000以上の大きな結果が出ると反応します。';

  @override
  String get catMoodSurprisedSemantic => '大きな結果に驚いている';

  @override
  String get catMoodPlayful => 'あまえんぼう';

  @override
  String get catMoodPlayfulDesc => '画面の猫をタップしてなでると喜びます。';

  @override
  String get catMoodPlayfulSemantic => '甘えている';

  @override
  String get catAvatarPetHint => 'タップして猫をなでる';

  @override
  String get settingsTitle => '設定';

  @override
  String get settingsSectionConfig => '基本設定';

  @override
  String get settingsSectionGuidesPrivacy => 'ガイドとプライバシー';

  @override
  String get settingsCatTitle => '猫とカラー';

  @override
  String get settingsCatHiddenSubtitle => '非表示 • プロモード有効';

  @override
  String get settingsAppearanceTitle => '外観と画面';

  @override
  String settingsThemeSummary(String theme) {
    return '$themeテーマ';
  }

  @override
  String get settingsScreenAwakeTag => '画面オン維持';

  @override
  String get settingsPortraitOnlyTag => '縦画面固定';

  @override
  String get settingsAudioTitle => 'サウンドと振動';

  @override
  String get settingsHapticsOn => '振動オン';

  @override
  String get settingsHapticsOff => '振動オフ';

  @override
  String get settingsSoundOn => 'サウンドオン';

  @override
  String get settingsSoundOff => 'サウンドオフ';

  @override
  String get settingsCalculationTitle => '計算と表示形式';

  @override
  String get settingsReplayOnboardingTitle => 'ようこそガイドを見る';

  @override
  String get settingsReplayOnboardingSubtitle => 'Catculadoraの初期ガイドをもう一度確認';

  @override
  String get settingsReplayTourTitle => '機能ツアーを見る';

  @override
  String get settingsReplayTourSubtitle => '電卓の主な機能をもう一度ハイライト表示';

  @override
  String get settingsMemoryGuideTitle => 'インタラクティブ・メモリガイド';

  @override
  String get settingsMemoryGuideSubtitle => 'MC・MR・M+・M−の使い方を練習しながら習得';

  @override
  String get settingsPrivacyTitle => 'プライバシーポリシー';

  @override
  String get settingsPrivacySubtitle => '外部ブラウザで開きます';

  @override
  String get settingsPrivacyCopyFallback => 'ブラウザを開けませんでした。リンクをコピーしました。';

  @override
  String get settingsAboutTitle => 'Catculadora • 広告なし＆オフライン';

  @override
  String get settingsAboutSubtitle =>
      '広告・サブスクなし。計算は100%オフライン、買い切りのProアップグレードに対応。';

  @override
  String get catSettingsColorTitle => '猫の毛色';

  @override
  String get catSettingsHiddenStatus => '非表示（プロモード有効）';

  @override
  String catSettingsSelectedStatus(String catName) {
    return '$catNameを選択中';
  }

  @override
  String get catSettingsProModeTitle => 'プロモード';

  @override
  String get catSettingsProModeSubtitle => '猫と装飾を非表示にしてシンプルな表示にします';

  @override
  String get catSettingsMoodsSectionTitle => '猫の表情・リアクション';

  @override
  String get catSettingsReactiveMoodsTitle => 'リアクション機能';

  @override
  String catSettingsReactiveAllOn(int count, int total) {
    return 'すべて有効（$count/$total）• 一括または個別にオフ可能';
  }

  @override
  String get catSettingsReactiveAllOff => 'すべてオフ • 猫は常に「ごきげん」のままになります';

  @override
  String catSettingsReactivePartial(int count, int total) {
    return '$count/$total 有効';
  }

  @override
  String get catSettingsBaseBadge => '基本';

  @override
  String get appearanceThemeTitle => 'アプリテーマ';

  @override
  String get appearanceThemeSubtitle => 'ライト・ダーク、または端末のテーマと配色（Material You）を選択';

  @override
  String get themeSystem => 'システム';

  @override
  String get themeLight => 'ライト';

  @override
  String get themeDark => 'ダーク';

  @override
  String get appearanceLanguageTitle => '言語';

  @override
  String get appearanceLanguageSubtitle => '端末の言語に従うか、手動で選択します';

  @override
  String get languageSystem => 'システム';

  @override
  String get appearanceKeepScreenOnTitle => '画面をオンのままにする';

  @override
  String get appearanceKeepScreenOnSubtitle => '電卓の使用中に画面が消灯しないようにします';

  @override
  String get appearanceAllowRotationTitle => '画面の回転を許可';

  @override
  String get appearanceAllowRotationSubtitle => 'オンで横画面に対応、オフで縦画面に固定します';

  @override
  String get audioHapticsTitle => '触覚フィードバック';

  @override
  String get audioHapticsSubtitle => 'キーや操作ボタンをタップした際のやさしい振動';

  @override
  String get audioSoundTitle => 'キー操作音';

  @override
  String get audioSoundSubtitle => '音楽を止めずにキーをタップしたときの効果音を再生します';

  @override
  String get audioCatSoundTitle => '猫の鳴き声';

  @override
  String get audioCatSoundSubtitle => '画面の猫をタップしてなでたときに鳴き声を再生します';

  @override
  String get calcAngleUnitTitle => '既定の角度単位';

  @override
  String get calcAngleUnitSubtitle => '起動時の三角関数（sin, cos, tan）に適用されます';

  @override
  String get calcAngleDegrees => '度 (DEG)';

  @override
  String get calcAngleRadians => 'ラジアン (RAD)';

  @override
  String get calcNumberFormatTitle => '桁区切りと小数点';

  @override
  String get groupingCommaDotDesc => 'カンマ区切り · 小数点はドット';

  @override
  String get groupingDotCommaDesc => 'ドット区切り · 小数点はカンマ';

  @override
  String get groupingSpaceDotDesc => 'スペース区切り · 小数点はドット';

  @override
  String get groupingSpaceCommaDesc => 'スペース区切り · 小数点はカンマ';

  @override
  String get groupingNoneDesc => '桁区切りなし';

  @override
  String get onboardingSkip => 'スキップ';

  @override
  String get onboardingClose => '閉じる';

  @override
  String get onboardingBack => '戻る';

  @override
  String get onboardingNext => '次へ';

  @override
  String get onboardingDone => '完了';

  @override
  String get onboardingStart => '計算をはじめる';

  @override
  String get onboardingStepWelcomeTitle => 'Catculadoraへようこそ！';

  @override
  String get onboardingStepWelcomeSubtitle =>
      '広告なし・100%オフラインで正確な電卓。結果に反応するかわいい猫と楽しく計算できます。';

  @override
  String get onboardingStepFeaturesTitle => '正確さと使いやすさを両立';

  @override
  String get onboardingStepFeaturesSubtitle =>
      '基本・関数モードの切替、メモリキー、検索できるローカル履歴を備えています。';

  @override
  String get onboardingStepPersonalizeTitle => '自分好みにカスタマイズ';

  @override
  String get onboardingStepPersonalizeSubtitle =>
      'テーマ・サウンド・プロモードを自由に設定できます。すべて無料で利用でき、設定からいつでも変更できます。';

  @override
  String get onboardingPetHint => '猫をタップしてあいさつ';

  @override
  String get onboardingBadgeOffline => '100% オフライン';

  @override
  String get onboardingBadgeFree => '広告なし';

  @override
  String get onboardingPreviewModes => '基本 • 関数';

  @override
  String get onboardingPreviewNoteSample => '正確な計算例';

  @override
  String get onboardingCapScientificTitle => '関数モード';

  @override
  String get onboardingCapScientificDetail => '三角関数、対数、べき乗、階乗に対応。';

  @override
  String get onboardingCapMemoryTitle => 'クイックメモリ';

  @override
  String get onboardingCapMemoryDetail => 'MC・MR・M+・M−キーを常に表示。';

  @override
  String get onboardingCapHistoryTitle => '検索できる履歴';

  @override
  String get onboardingCapHistoryDetail => '端末内に計算を保存し、メモを追加してすぐ検索できます。';

  @override
  String get onboardingChooseCat => '猫を選ぶ';

  @override
  String get onboardingKeySoundsTitle => 'キー操作音';

  @override
  String get onboardingKeySoundsSubtitle => 'タップ時のやさしいオフライン効果音';

  @override
  String tourQuickGuideProgress(int current, int total) {
    return 'クイックガイド • $current/$total';
  }

  @override
  String get tourTryMemoryGuide => 'メモリガイドを試す';

  @override
  String get tourGotIt => 'わかりました！';

  @override
  String get tourCatTitle => 'インタラクティブな猫';

  @override
  String get tourCatDesc => 'いつでもタップしてなでられます。大きな数値やエラー、無操作にも反応します。';

  @override
  String get tourModeTitle => '基本・関数モード切替';

  @override
  String get tourModeDesc =>
      'ここをタップすると基本電卓と関数電卓（sin, cos, √, xʸ, !）を瞬時に切り替えられます。';

  @override
  String get tourDisplayTitle => 'リアルタイム表示・コピー・メモ';

  @override
  String get tourDisplayDesc =>
      '入力しながら結果を確認でき、長押しでコピー、＝の後にメモアイコンをタップすると計算にメモを付けて履歴から検索できます。';

  @override
  String get tourMemoryTitle => 'メモリバー';

  @override
  String get tourMemoryDesc => 'M+・M−で数値を加減算し、MRで保存した値を呼び出し、MCでメモリをクリアします。';

  @override
  String get tourActionsTitle => '履歴と設定';

  @override
  String get tourActionsDesc =>
      'ローカル履歴で計算を検索・再利用したり、設定でテーマや猫、音、数値形式をカスタマイズできます。';

  @override
  String get memoryGuideTitle => 'メモリガイド';

  @override
  String get memoryGuideModeGuide => 'ガイド';

  @override
  String get memoryGuideModeFree => '自由練習';

  @override
  String memoryGuideStepProgress(int current, int total) {
    return 'ステップ $current/$total';
  }

  @override
  String get memoryGuideNextStep => '次のステップ';

  @override
  String get memoryGuideSeeSummary => 'まとめを見る';

  @override
  String get memoryGuideOnScreen => '画面の値';

  @override
  String get memoryGuideChooseNumber => '画面の数値を選択';

  @override
  String get memoryGuideClearZero => 'クリア (0)';

  @override
  String get memoryGuideTapLabel => 'タップ';

  @override
  String get memoryGuideFreeIntro => '自由に練習：画面の数値を選んで M+・M−・MR・MC を試してみましょう。';

  @override
  String memoryGuideWrongKeyHint(
    String actionLabel,
    String actionTitle,
    String expectedLabel,
  ) {
    return 'それは $actionLabel（$actionTitle）です。このステップでは $expectedLabel を押してみましょう。';
  }

  @override
  String memoryGuideFreeAddFeedback(int screenValue, int memoryValue) {
    return 'M+ で $screenValue を加算 → メモリは $memoryValue です。';
  }

  @override
  String memoryGuideFreeSubFeedback(int screenValue, int memoryValue) {
    return 'M− で $screenValue を減算 → メモリは $memoryValue です。';
  }

  @override
  String memoryGuideFreeRecallFeedback(int memoryValue) {
    return 'MR で $memoryValue を画面に呼び出しました。';
  }

  @override
  String get memoryGuideFreeClearFeedback => 'MC でメモリを 0 にクリアしました。';

  @override
  String get memoryGuideDoneTitle => 'メモリ機能をマスターしました！';

  @override
  String get memoryGuideDoneBody =>
      'キーボード上部のバーから、いつでも小計の加算・割引の減算・結果の呼び出しができます。';

  @override
  String get memoryGuideDoneBack => '戻る';

  @override
  String get memoryGuideDonePractice => '自由に練習する';

  @override
  String get memoryGuideDoneRestart => 'もう一度やる';

  @override
  String get memoryGuideCheatSheetTitle => 'クイック早見表';

  @override
  String get memoryGuideCheatAdd => '画面の値をメモリに加算します。';

  @override
  String get memoryGuideCheatSub => '画面の値をメモリから減算します。';

  @override
  String get memoryGuideCheatRecall => 'メモリに保存された値を計算に挿入します。';

  @override
  String get memoryGuideCheatClear => 'メモリを消去して 0 に戻します。';

  @override
  String get memoryGuideStep1Title => 'M+ で値を保存する';

  @override
  String get memoryGuideStep1Instruction =>
      '画面に100の出費があるとします。M+ を押してメモリに加算・保存しましょう。';

  @override
  String get memoryGuideStep1Feedback => 'OK！メモリに 100 が保存されました。';

  @override
  String get memoryGuideStep2Title => 'M+ でもう1つ加算する';

  @override
  String get memoryGuideStep2Instruction =>
      '別の出費 25 を計算しました。もう一度 M+ を押すと、前の 100 を保ったまま加算されます（100 + 25）。';

  @override
  String get memoryGuideStep2Feedback => '素晴らしい！メモリは自動で 125 になりました。';

  @override
  String get memoryGuideStep3Title => 'M− で割引を引く';

  @override
  String get memoryGuideStep3Instruction =>
      '15 の割引がありました。M− を押して保存中の合計から直接引きましょう（125 − 15）。';

  @override
  String get memoryGuideStep3Feedback => 'ぴったり！メモリは 110 になりました。';

  @override
  String get memoryGuideStep4Title => 'MR で合計を呼び出す';

  @override
  String get memoryGuideStep4Instruction =>
      '画面をクリア（0）しても合計は残っています。MR を押して 110 を画面に戻しましょう。';

  @override
  String get memoryGuideStep4Feedback => '完璧です！MR で 110 を呼び出して計算を続けられます。';

  @override
  String get memoryGuideStep5Title => 'MC でメモリをクリアする';

  @override
  String get memoryGuideStep5Instruction =>
      '計算が終わったら MC を押してメモリを空にし、0 にリセットしましょう。';

  @override
  String get memoryGuideStep5Feedback => '完了！メモリが 0 に戻りました。';

  @override
  String get proBadge => 'PRO';

  @override
  String get proScreenTitle => 'Catculadora Pro';

  @override
  String get proHeroSubtitle => '1回限りの買い切り。広告もサブスクもなく、解除後は100%オフラインで利用できます。';

  @override
  String get proActiveBannerTitle => 'Catculadora Pro 有効！';

  @override
  String get proActiveBannerSubtitle => 'すべてのPro機能が永久に利用可能です。ご支援ありがとうございます！';

  @override
  String proBuyButtonWithPrice(String price) {
    return 'Proを解除 • $price';
  }

  @override
  String get proBuyButtonDefault => 'Catculadora Pro を解除（買い切り）';

  @override
  String get proRestoreButton => '購入を復元';

  @override
  String get proOneTimeNote => 'Google Playでの1回限りの購入 • サブスクリプションや継続課金はありません。';

  @override
  String get proStoreUnavailable =>
      '現在Google Playに接続できません。購入・復元にはインターネット接続が必要です。';

  @override
  String get proProductNotFound =>
      'Catculadora Pro は Google Play Console でまだ公開されていません。';

  @override
  String get proPurchasePending => 'Google Playで購入の確認を待っています。';

  @override
  String get proPurchaseCancelled => '購入がキャンセルされました。';

  @override
  String get proPurchaseError => '購入を完了できませんでした。もう一度お試しください。';

  @override
  String get proPurchaseUnlocked => '完了！Catculadora Pro が解除されました。';

  @override
  String get proNothingToRestore =>
      'この Google Play アカウントでは Catculadora Pro の過去の購入が見つかりませんでした。';

  @override
  String get proVerificationFailed =>
      'Google Play で購入を確認できませんでした。アカウントを確認してもう一度お試しください。';

  @override
  String get proFeatureCoatsTitle => '追加の猫カラー5種類';

  @override
  String get proFeatureCoatsDesc => '黒猫に加えて白・茶トラ・グレー・シャム・三毛を解除できます。';

  @override
  String get proFeatureMoodsTitle => '猫のリアクション管理';

  @override
  String get proFeatureMoodsDesc => '各リアクションを個別または一括でオン・オフできます。';

  @override
  String get proFeatureSoundsTitle => 'キー操作音のカスタマイズ';

  @override
  String get proFeatureSoundsDesc => 'クラシック・ソフト・メカニカル・マリンバからキー音を選べます。';

  @override
  String get proFeatureFormattingTitle => '5種類の数値表示形式';

  @override
  String get proFeatureFormattingDesc =>
      '桁区切りと小数点を自由に設定できます（1,234.56 / 1.234,56 / 1 234.56など）。';

  @override
  String get proFeatureScreenAwakeTitle => '画面をオンのまま維持';

  @override
  String get proFeatureScreenAwakeDesc => '長時間の計算中でも画面が消灯しないようにします。';

  @override
  String get settingsProCardTitle => 'Catculadora Pro';

  @override
  String get settingsProCardActiveSubtitle => '解除済み • すべてのPro機能が有効';

  @override
  String get settingsProCardLockedSubtitle =>
      '買い切り • 猫カラー5種・キー音・表情管理・表示形式・画面オン維持';

  @override
  String get audioKeySoundStyleTitle => 'キー操作音のスタイル';

  @override
  String get audioKeySoundStyleSubtitle => '100%オフラインのクリック音を選択（クラシックは無料、他はPro）';

  @override
  String get keySoundClassic => 'クラシック';

  @override
  String get keySoundSoft => 'ソフト';

  @override
  String get keySoundMechanical => 'メカニカル';

  @override
  String get keySoundMarimba => 'マリンバ';

  @override
  String proPreviewCatTitle(String coat) {
    return 'プレビュー：$coat';
  }

  @override
  String proPreviewSoundTitle(String style) {
    return 'サウンド試聴：$style';
  }

  @override
  String get proPreviewFormatTitle => '表示形式のプレビュー';

  @override
  String get proPreviewUnlockButton => 'Proでロック解除';

  @override
  String get noteAddTooltip => 'メモを追加';

  @override
  String get noteEditTooltip => 'メモを編集';

  @override
  String get noteDialogAddTitle => 'メモを追加';

  @override
  String get noteDialogEditTitle => 'メモを編集';

  @override
  String get noteFieldHint => '例：家賃、買い物、割引...';

  @override
  String get noteSaveError => 'メモを保存できませんでした。';

  @override
  String get noteSaveButton => '保存';

  @override
  String get noteRemoveButton => '削除';
}
