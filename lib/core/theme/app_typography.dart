import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Sistema tipográfico 100 % offline de Catculadora.
///
/// - `Nunito`: interfaz general, navegación, botones textuales y ajustes.
/// - `JetBrains Mono` con [FontFeature.tabularFigures]: obligatorio en displays,
///   expresiones, vista previa en vivo e historial.
abstract final class AppTypography {
  static const String uiFontFamily = 'Nunito';
  static const String numericFontFamily = 'JetBrains Mono';
  static const List<FontFeature> tabularFeatures = <FontFeature>[
    FontFeature.tabularFigures(),
  ];

  /// Desactiva descargas HTTP de fuentes para garantizar funcionamiento 100 % offline.
  static void configureOfflineFonts() {
    GoogleFonts.config.allowRuntimeFetching = false;
  }

  /// Construye el [TextTheme] general con `Nunito` para UI y `JetBrains Mono`
  /// con figuras tabulares en roles de display numérico.
  static TextTheme buildTextTheme({
    required Color primaryTextColor,
    required Color secondaryTextColor,
    bool useGoogleFonts = true,
  }) {
    TextStyle uiStyle({
      required double fontSize,
      required FontWeight fontWeight,
      required Color color,
      double? height,
      double? letterSpacing,
    }) {
      final base = TextStyle(
        fontFamily: uiFontFamily,
        fontSize: fontSize,
        fontWeight: fontWeight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );
      if (!useGoogleFonts) {
        return base;
      }
      return GoogleFonts.nunito(textStyle: base);
    }

    return TextTheme(
      displayLarge: numericStyle(
        fontSize: 48,
        fontWeight: FontWeight.w700,
        color: primaryTextColor,
        height: 1.1,
        useGoogleFonts: useGoogleFonts,
      ),
      displayMedium: numericStyle(
        fontSize: 36,
        color: primaryTextColor,
        height: 1.15,
        useGoogleFonts: useGoogleFonts,
      ),
      displaySmall: numericStyle(
        fontSize: 28,
        fontWeight: FontWeight.w500,
        color: secondaryTextColor,
        height: 1.2,
        useGoogleFonts: useGoogleFonts,
      ),
      headlineMedium: uiStyle(
        fontSize: 24,
        fontWeight: FontWeight.w700,
        color: primaryTextColor,
      ),
      titleLarge: uiStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: primaryTextColor,
      ),
      titleMedium: uiStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: primaryTextColor,
      ),
      bodyLarge: uiStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        color: primaryTextColor,
      ),
      bodyMedium: uiStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: secondaryTextColor,
      ),
      labelLarge: uiStyle(
        fontSize: 16,
        fontWeight: FontWeight.w700,
        color: primaryTextColor,
        letterSpacing: 0.2,
      ),
      labelMedium: uiStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: secondaryTextColor,
      ),
    );
  }

  /// Estilo numérico obligatorio con `JetBrains Mono` y `FontFeature.tabularFigures()`.
  static TextStyle numericStyle({
    required double fontSize,
    required Color color,
    FontWeight fontWeight = FontWeight.w600,
    double? height,
    double? letterSpacing,
    bool useGoogleFonts = true,
  }) {
    final base = TextStyle(
      fontFamily: numericFontFamily,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
      fontFeatures: tabularFeatures,
    );
    if (!useGoogleFonts) {
      return base;
    }
    return GoogleFonts.jetBrainsMono(
      textStyle: base,
    ).copyWith(fontFeatures: tabularFeatures);
  }
}
