import '../../../core/platform/key_sound_style.dart';
import '../../../core/theme/cat_appearance.dart';
import '../../settings/domain/entities/number_grouping_style.dart';

export '../../../core/platform/key_sound_style.dart';

/// Funcionalidades incluidas en la compra única vitalicia **Catculadora Pro**.
enum ProFeature {
  extraCatCoats,
  catMoodControls,
  keySoundStyles,
  numberGroupingStyles,
  keepScreenOn,
}

/// Reglas puras (Dart puro, sin dependencias de Flutter) del modelo Freemium
/// de pago único de **Catculadora Pro**.
abstract final class ProPolicy {
  /// ID del producto único no consumible en Google Play Console.
  static const String productId = 'catculadora_pro';

  /// Application ID oficial de Android usado para validar recibos locales.
  static const String androidPackageName = 'com.poncho28dev.catculadora';

  /// En la versión gratuita solo está disponible el gato negro; los otros 5
  /// pelajes (Blanco, Naranja, Gris, Siamés y Calicó) se desbloquean en Pro.
  static bool isCatCoatFree(CatAppearance appearance) =>
      appearance == CatAppearance.blackCat;

  static bool isGroupingStyleFree(NumberGroupingStyle style) =>
      style == NumberGroupingStyle.commaDot;

  static bool isKeySoundStyleFree(KeySoundStyle style) => !style.isPro;
}
