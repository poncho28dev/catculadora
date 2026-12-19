import 'package:flutter/services.dart';

/// Contrato para permitir la rotación libre de la pantalla o fijarla en
/// orientación vertical según la preferencia del usuario.
abstract interface class ScreenOrientationService {
  Future<void> setAllowRotation({required bool allowed});
}

/// Implementación sobre [SystemChrome.setPreferredOrientations] (100 % offline,
/// sin permisos adicionales).
final class PlatformScreenOrientationService
    implements ScreenOrientationService {
  const PlatformScreenOrientationService();

  @override
  Future<void> setAllowRotation({required bool allowed}) async {
    try {
      await SystemChrome.setPreferredOrientations(
        allowed
            ? const <DeviceOrientation>[]
            : const <DeviceOrientation>[DeviceOrientation.portraitUp],
      );
    } on MissingPluginException {
      // Silencio seguro en entornos de prueba sin canal nativo.
    } catch (_) {
      // Evita propagar errores de plataforma hacia la UI.
    }
  }
}
