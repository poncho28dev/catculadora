import '../../features/settings/domain/entities/number_grouping_style.dart';
import '../theme/cat_appearance.dart';

/// Funcionalidades incluidas en la compra única vitalicia **Catculadora Pro**.
enum ProFeature {
  extraCatCoats,
  unlimitedHistoryAndSearch,
  catMoodControls,
  keySoundStyles,
  numberGroupingStyles,
  keepScreenOn,
}

/// Estilos de sonido 100 % offline disponibles para las teclas.
enum KeySoundStyle {
  classic(isPro: false),
  soft(isPro: true),
  mechanical(isPro: true),
  marimba(isPro: true);

  const KeySoundStyle({required this.isPro});

  final bool isPro;
}

/// Reglas puras (Dart puro, sin dependencias de Flutter) del modelo Freemium
/// de pago único de **Catculadora Pro**.
abstract final class ProPolicy {
  /// ID del producto único no consumible en Google Play Console.
  static const String productId = 'catculadora_pro';

  /// Límite de cálculos visibles en el historial para usuarios gratuitos.
  static const int freeHistoryLimit = 10;

  static bool isCatCoatFree(CatAppearance appearance) =>
      appearance == CatAppearance.blackCat ||
      appearance == CatAppearance.whiteCat;

  static bool isGroupingStyleFree(NumberGroupingStyle style) =>
      style == NumberGroupingStyle.commaDot;

  static bool isKeySoundStyleFree(KeySoundStyle style) => !style.isPro;
}
