/// Clases de tamaño de ventana alineadas con Material 3 y las reglas de diseño
/// 100 % responsive de Catculador (siempre evaluadas mediante `LayoutBuilder`).
enum WindowSizeClass {
  /// `< 600 dp`: teléfonos en vertical y ventanas divididas estrechas.
  compact,

  /// `600 dp - 840 dp`: teléfonos en horizontal, plegables desplegados, tablets compactas.
  medium,

  /// `> 840 dp`: tablets grandes y modo escritorio Android.
  expanded;

  static const double compactMaxWidth = 600.0;
  static const double expandedMinWidth = 840.0;
  static const double shortHeightThreshold = 480.0;

  static WindowSizeClass fromWidth(double width) {
    if (width < compactMaxWidth) {
      return WindowSizeClass.compact;
    }
    if (width <= expandedMinWidth) {
      return WindowSizeClass.medium;
    }
    return WindowSizeClass.expanded;
  }
}
