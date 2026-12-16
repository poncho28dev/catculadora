import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Configuración de barras del sistema Android con Edge-to-Edge obligatorio.
abstract final class SystemUiConfig {
  /// Activa el modo Edge-to-Edge desde Flutter al iniciar la aplicación.
  static Future<void> enableEdgeToEdge() {
    return SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }

  /// Devuelve el [SystemUiOverlayStyle] con iconos de barra sincronizados con
  /// el brillo efectivo del tema actual.
  static SystemUiOverlayStyle overlayStyleFor(Brightness brightness) {
    final isDark = brightness == Brightness.dark;
    return SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: Colors.transparent,
      systemNavigationBarDividerColor: Colors.transparent,
      systemNavigationBarIconBrightness: isDark
          ? Brightness.light
          : Brightness.dark,
      systemNavigationBarContrastEnforced: false,
    );
  }
}
