import 'package:flutter/services.dart';

/// Contrato para mantener la pantalla encendida sin requerir permisos extra
/// (usa `FLAG_KEEP_SCREEN_ON` nativo en Android).
abstract interface class ScreenAwakeService {
  Future<void> setKeepScreenOn({required bool enabled});
}

/// Implementación nativa vía [MethodChannel] hacia `MainActivity.kt`.
final class PlatformScreenAwakeService implements ScreenAwakeService {
  const PlatformScreenAwakeService();

  static const MethodChannel _channel = MethodChannel(
    'com.poncho28dev.catculadora/screen_awake',
  );

  @override
  Future<void> setKeepScreenOn({required bool enabled}) async {
    try {
      await _channel.invokeMethod<void>('setKeepScreenOn', <String, Object>{
        'enabled': enabled,
      });
    } on MissingPluginException {
      // Silencio seguro en entornos de prueba sin canal nativo de Android.
    } catch (_) {
      // Evita propagar errores de plataforma hacia la UI.
    }
  }
}
