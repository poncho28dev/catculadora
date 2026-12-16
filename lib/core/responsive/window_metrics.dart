import 'package:flutter/rendering.dart';

import 'breakpoints.dart';

/// Métricas derivadas únicamente de [BoxConstraints] reales (via `LayoutBuilder`),
/// sin depender de `OrientationBuilder` ni detección de hardware.
final class WindowMetrics {
  const WindowMetrics({
    required this.maxWidth,
    required this.maxHeight,
    required this.sizeClass,
    required this.isShortHeight,
  });

  factory WindowMetrics.fromConstraints(BoxConstraints constraints) {
    final width = constraints.maxWidth;
    final height = constraints.maxHeight;
    return WindowMetrics(
      maxWidth: width,
      maxHeight: height,
      sizeClass: WindowSizeClass.fromWidth(width),
      isShortHeight: height < WindowSizeClass.shortHeightThreshold,
    );
  }

  final double maxWidth;
  final double maxHeight;
  final WindowSizeClass sizeClass;
  final bool isShortHeight;

  /// Determina si la pantalla debe usar distribución de dos paneles
  /// (horizontal, plegables o tablets).
  bool get useTwoPaneLayout =>
      sizeClass != WindowSizeClass.compact || isShortHeight;

  /// Espaciado proporcional sugerido entre teclas según el espacio disponible.
  double get keySpacing {
    return switch (sizeClass) {
      WindowSizeClass.compact => isShortHeight ? 6.0 : 10.0,
      WindowSizeClass.medium => 10.0,
      WindowSizeClass.expanded => 12.0,
    };
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is WindowMetrics &&
            other.maxWidth == maxWidth &&
            other.maxHeight == maxHeight &&
            other.sizeClass == sizeClass &&
            other.isShortHeight == isShortHeight);
  }

  @override
  int get hashCode =>
      Object.hash(maxWidth, maxHeight, sizeClass, isShortHeight);
}
