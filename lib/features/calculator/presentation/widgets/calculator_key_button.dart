import 'package:flutter/material.dart';

import '../../../../core/theme/theme.dart';

enum CalculatorKeyVariant {
  digit,
  operatorKey,
  action,
  equals,
  scientific,
  memory,
  accentToggle,
}

/// Botón de tecla 100 % proporcional (sin altura ni anchura fijas).
///
/// Escala internamente su etiqueta mediante [FittedBox] para garantizar cero
/// overflows en pantallas compactas, modo horizontal y escalado de texto.
class CalculatorKeyButton extends StatelessWidget {
  const CalculatorKeyButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.labelWidget,
    this.variant = CalculatorKeyVariant.digit,
    this.semanticLabel,
    this.semanticHint,
    this.onLongPressHint,
    this.semanticSelected,
    this.isNumericLabel = false,
    this.onLongPress,
    this.isActive = false,
    this.cornerDecoration,
    super.key,
  });

  final String label;
  final IconData? icon;
  final Widget? labelWidget;
  final VoidCallback onPressed;
  final VoidCallback? onLongPress;
  final CalculatorKeyVariant variant;
  final String? semanticLabel;
  final String? semanticHint;
  final String? onLongPressHint;
  final bool? semanticSelected;
  final bool isNumericLabel;
  final bool isActive;
  final Widget? cornerDecoration;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final catTheme = context.catTheme;

    final (backgroundColor, foregroundColor, borderSide) = switch (variant) {
      CalculatorKeyVariant.digit => (
        catTheme.digitKeySurface,
        colorScheme.onSurface,
        BorderSide.none,
      ),
      CalculatorKeyVariant.operatorKey => (
        catTheme.operatorKeySurface,
        colorScheme.onSurface,
        BorderSide.none,
      ),
      CalculatorKeyVariant.action => (
        catTheme.actionKeySurface,
        catTheme.actionKeyForeground,
        BorderSide.none,
      ),
      CalculatorKeyVariant.equals => (
        catTheme.equalsKeySurface,
        catTheme.equalsKeyForeground,
        BorderSide.none,
      ),
      CalculatorKeyVariant.scientific => (
        catTheme.scientificKeySurface,
        colorScheme.onSurface,
        BorderSide(color: colorScheme.outline.withValues(alpha: 0.45)),
      ),
      CalculatorKeyVariant.memory => (
        isActive
            ? colorScheme.primary.withValues(alpha: 0.26)
            : colorScheme.primary.withValues(alpha: 0.13),
        isActive ? colorScheme.primary : colorScheme.onSurface,
        BorderSide(
          color: isActive
              ? colorScheme.primary
              : colorScheme.outline.withValues(alpha: 0.8),
          width: isActive ? 1.6 : 1.2,
        ),
      ),
      CalculatorKeyVariant.accentToggle => (
        isActive
            ? colorScheme.primary.withValues(alpha: 0.22)
            : catTheme.scientificKeySurface,
        isActive ? colorScheme.primary : colorScheme.onSurface,
        BorderSide(
          color: isActive
              ? colorScheme.primary
              : colorScheme.outline.withValues(alpha: 0.45),
        ),
      ),
    };

    final baseFontSize = switch (variant) {
      CalculatorKeyVariant.digit => 28.0,
      CalculatorKeyVariant.operatorKey => 30.0,
      CalculatorKeyVariant.equals => 34.0,
      CalculatorKeyVariant.action => 21.0,
      CalculatorKeyVariant.scientific => 18.5,
      CalculatorKeyVariant.memory => 18.0,
      CalculatorKeyVariant.accentToggle => 16.5,
    };

    final textStyle = isNumericLabel
        ? AppTypography.numericStyle(
            fontSize: baseFontSize,
            fontWeight: FontWeight.w700,
            color: foregroundColor,
            useGoogleFonts: false,
          )
        : (theme.textTheme.labelLarge ?? const TextStyle()).copyWith(
            fontSize: baseFontSize,
            color: foregroundColor,
            fontWeight: FontWeight.w800,
          );

    final radius =
        variant == CalculatorKeyVariant.memory ||
            variant == CalculatorKeyVariant.scientific ||
            variant == CalculatorKeyVariant.accentToggle
        ? 14.0
        : 18.0;

    return Semantics(
      button: true,
      excludeSemantics: true,
      label: semanticLabel ?? label,
      hint: semanticHint,
      onLongPressHint: onLongPressHint,
      selected:
          semanticSelected ??
          (variant == CalculatorKeyVariant.accentToggle ? isActive : null),
      child: Material(
        color: backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: borderSide,
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          onLongPress: onLongPress,
          child: SizedBox.expand(
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (cornerDecoration != null)
                  Positioned(top: 5, right: 6, child: cornerDecoration!),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 3,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: icon != null
                        ? Icon(
                            icon,
                            size: baseFontSize + 6,
                            color: foregroundColor,
                          )
                        : labelWidget != null
                        ? DefaultTextStyle.merge(
                            style: textStyle,
                            child: labelWidget!,
                          )
                        : Text(
                            label,
                            maxLines: 1,
                            softWrap: false,
                            style: textStyle,
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
