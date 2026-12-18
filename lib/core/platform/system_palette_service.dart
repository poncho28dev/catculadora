import 'package:flutter/services.dart';

/// Paleta dinámica de colores del sistema (Material You en Android 12+).
final class SystemDynamicPalette {
  const SystemDynamicPalette({
    required this.accent1,
    this.accent2,
    this.accent3,
  });

  final Color accent1;
  final Color? accent2;
  final Color? accent3;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is SystemDynamicPalette &&
            other.accent1 == accent1 &&
            other.accent2 == accent2 &&
            other.accent3 == accent3);
  }

  @override
  int get hashCode => Object.hash(accent1, accent2, accent3);
}

/// Contrato desacoplado para consultar la paleta de colores del sistema operativo.
abstract interface class SystemPaletteService {
  Future<SystemDynamicPalette?> loadPalette();
}

/// Implementación nativa vía [MethodChannel] hacia `MainActivity.kt` que lee
/// `android.R.color.system_accent1_500`, `system_accent2_500` y `system_accent3_500`
/// en Android 12+ (API 31+) sin dependencias externas ni permisos.
final class PlatformSystemPaletteService implements SystemPaletteService {
  const PlatformSystemPaletteService();

  static const MethodChannel _channel = MethodChannel(
    'com.poncho28dev.catculadora/system_palette',
  );

  @override
  Future<SystemDynamicPalette?> loadPalette() async {
    try {
      final raw = await _channel.invokeMapMethod<String, dynamic>(
        'getSystemPalette',
      );
      if (raw == null) {
        return null;
      }
      final accent1 = raw['accent1'];
      if (accent1 is! int) {
        return null;
      }
      final accent2 = raw['accent2'];
      final accent3 = raw['accent3'];
      return SystemDynamicPalette(
        accent1: Color(accent1),
        accent2: accent2 is int ? Color(accent2) : null,
        accent3: accent3 is int ? Color(accent3) : null,
      );
    } on MissingPluginException {
      return null;
    } catch (_) {
      return null;
    }
  }
}
