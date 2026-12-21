import 'package:flutter/material.dart';

/// Paletas oficiales de Catculador siguiendo el Principio de Contraste Inverso.
///
/// - **Tema Claro (`Light`)**: Superficies pastel cálidas/crema con **Gato Negro**.
/// - **Tema Oscuro (`Dark`)**: Superficies oscuras/AMOLED con **Gato Blanco**.
abstract final class AppColors {
  // --- Tema Claro (Pastel cálido + Gato Negro) ---
  static const Color lightBackground = Color(0xFFFFF3E2);
  static const Color lightSurface = Color(0xFFFFE2BC);
  static const Color lightSurfaceHigh = Color(0xFFF7D2A3);
  static const Color lightSurfaceLowest = Color(0xFFFFF9F0);
  static const Color lightSelectionContainer = Color(0xFFF0B36B);
  static const Color lightAccent = Color(0xFF8A4B0E);
  static const Color lightOnAccent = Color(0xFFFFFFFF);
  static const Color lightEqualsAccent = Color(0xFFE99B4D);
  static const Color lightOnEqualsAccent = Color(0xFF2D241E);
  static const Color lightTextPrimary = Color(0xFF2D241E);
  static const Color lightTextSecondary = Color(0xFF6E5A4B);
  static const Color lightOutline = Color(0xFF8C745D);
  static const Color lightError = Color(0xFFB33A3A);
  static const Color lightErrorContainer = Color(0xFFFADCD9);
  static const Color lightOnErrorContainer = Color(0xFF631E1E);

  // Colores del Gato Negro (fallback SVG en tema claro)
  static const Color blackCatFur = Color(0xFF241E1B);
  static const Color blackCatInnerEar = Color(0xFFF2B5A7);
  static const Color blackCatEyes = Color(0xFFF6C667);
  static const Color blackCatBlush = Color(0xFFE89D8C);

  // --- Tema Oscuro (Nocturno/AMOLED + Gato Blanco) ---
  static const Color darkBackground = Color(0xFF16151C);
  static const Color darkSurface = Color(0xFF23212D);
  static const Color darkSurfaceHigh = Color(0xFF2E2B3B);
  static const Color darkSurfaceLowest = Color(0xFF0E0D12);
  static const Color darkSelectionContainer = Color(0xFF4A3B6E);
  static const Color darkAccent = Color(0xFFC2A8F5);
  static const Color darkOnAccent = Color(0xFF16151C);
  static const Color darkTextPrimary = Color(0xFFF4F0FF);
  static const Color darkTextSecondary = Color(0xFFB4ABC9);
  static const Color darkOutline = Color(0xFF7A7391);
  static const Color darkError = Color(0xFFF28B82);
  static const Color darkErrorContainer = Color(0xFF3D2429);
  static const Color darkOnErrorContainer = Color(0xFFFFDAD6);

  // Colores del Gato Blanco (fallback SVG en tema oscuro)
  static const Color whiteCatFur = Color(0xFFF4F0FF);
  static const Color whiteCatInnerEar = Color(0xFFE5B8D9);
  static const Color whiteCatEyes = Color(0xFF9674CC);
  static const Color whiteCatBlush = Color(0xFFD5A8E0);
}
