import 'package:flutter/services.dart';

/// Contrato desacoplado para abrir enlaces externos en el navegador del sistema
/// sin declarar permisos de red en la aplicación.
abstract interface class ExternalLinkService {
  Future<bool> openUrl(String url);
}

/// Implementación nativa vía [MethodChannel] hacia `MainActivity.kt` usando
/// `Intent.ACTION_VIEW` (no requiere `android.permission.INTERNET`).
final class PlatformExternalLinkService implements ExternalLinkService {
  const PlatformExternalLinkService();

  static const MethodChannel _channel = MethodChannel(
    'com.poncho28dev.catculadora/external_link',
  );

  @override
  Future<bool> openUrl(String url) async {
    try {
      final launched = await _channel.invokeMethod<bool>(
        'openExternalUrl',
        <String, Object>{'url': url},
      );
      return launched ?? false;
    } on MissingPluginException {
      return false;
    } catch (_) {
      return false;
    }
  }
}
