import 'package:flutter/services.dart';

/// Niveles de retroalimentación háptica para las interacciones de Catculador.
enum CatHapticType { digit, operatorKey, equalsOrClear, error, petCat }

/// Contrato de servicio háptico desacoplado para pruebas unitarias y de widgets.
abstract interface class HapticService {
  Future<void> trigger(CatHapticType type, {required bool enabled});
}

/// Implementación nativa usando [HapticFeedback] de Flutter.
final class PlatformHapticService implements HapticService {
  const PlatformHapticService();

  @override
  Future<void> trigger(CatHapticType type, {required bool enabled}) async {
    if (!enabled) {
      return;
    }
    switch (type) {
      case CatHapticType.digit:
        await HapticFeedback.selectionClick();
      case CatHapticType.operatorKey:
      case CatHapticType.petCat:
        await HapticFeedback.lightImpact();
      case CatHapticType.equalsOrClear:
        await HapticFeedback.mediumImpact();
      case CatHapticType.error:
        await HapticFeedback.heavyImpact();
    }
  }
}
