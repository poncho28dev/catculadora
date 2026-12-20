import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/math_engine/math_engine.dart';
import '../../../../core/theme/theme.dart';
import '../../../cat_companion/presentation/widgets/kawaii_paw_mark.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../domain/entities/calculator_mode.dart';
import '../providers/calculator_controller.dart';

/// Display expansible de la calculadora con `JetBrains Mono` tabular obligatorio.
///
/// Nunca fija tamaños absolutos: escala automáticamente números largos y ofrece
/// copia al portapapeles con pulsación prolongada.
class CalculatorDisplayPanel extends ConsumerWidget {
  const CalculatorDisplayPanel({
    super.key,
    this.compact = false,
    this.showModeToggle = false,
    this.modeToggleAnchorKey,
  });

  final bool compact;
  final bool showModeToggle;
  final GlobalKey? modeToggleAnchorKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final calcState = ref.watch(calculatorControllerProvider);
    final groupingStyle = ref.watch(
      settingsControllerProvider.select((s) => s.effectiveNumberGroupingStyle),
    );
    final professionalMode = ref.watch(
      settingsControllerProvider.select((s) => s.professionalMode),
    );
    final formatter = ref.watch(formatDisplayNumberUseCaseProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final catTheme = context.catTheme;
    final l10n = context.l10n;

    final primaryRaw = calcState.expression.isEmpty
        ? calcState.displayResult
        : calcState.expression;
    final primaryDisplay =
        calcState.justEvaluated || calcState.expression.isEmpty
        ? formatter(primaryRaw, style: groupingStyle)
        : primaryRaw;

    final secondaryText = calcState.lastCompletedExpression;
    final previewFormatted = calcState.livePreview.isEmpty
        ? ''
        : '= ${formatter(calcState.livePreview, style: groupingStyle)}';
    final errorMessage = calcState.errorType != null
        ? l10n.mathErrorMessage(calcState.errorType!)
        : '';

    Future<void> copyDisplayValue() async {
      final copyValue = calcState.justEvaluated
          ? calcState.displayResult
          : (calcState.livePreview.isNotEmpty
                ? calcState.livePreview
                : primaryRaw);
      if (copyValue.isEmpty) {
        return;
      }
      await Clipboard.setData(ClipboardData(text: copyValue));
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(l10n.copiedValue(copyValue)),
              behavior: SnackBarBehavior.floating,
              duration: const Duration(milliseconds: 1400),
            ),
          );
      }
    }

    final minControlHeight = compact ? 36.0 : 48.0;

    return Container(
      decoration: BoxDecoration(
        color: catTheme.displaySurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: calcState.hasError
              ? colorScheme.error.withValues(alpha: 0.7)
              : colorScheme.outline.withValues(alpha: 0.45),
        ),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 14 : 18,
        vertical: compact ? 6 : 8,
      ),
      child: Stack(
        children: [
          if (!professionalMode)
            Positioned(
              left: 0,
              bottom: 0,
              child: KawaiiPawMark(
                size: compact ? 22 : 28,
                angle: -0.22,
                color: catTheme.catFurColor.withValues(alpha: 0.11),
              ),
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Indicadores interactivos: modo Básica/Científica, memoria y ángulo.
              Row(
                children: [
                  Flexible(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (showModeToggle)
                            Padding(
                              key: modeToggleAnchorKey,
                              padding: const EdgeInsets.only(right: 4),
                              child: Semantics(
                                button: true,
                                excludeSemantics: true,
                                label: calcState.mode == CalculatorMode.basic
                                    ? l10n.switchToScientific
                                    : l10n.switchToBasic,
                                child: Material(
                                  type: MaterialType.transparency,
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(12),
                                    onTap: () => ref
                                        .read(
                                          calculatorControllerProvider.notifier,
                                        )
                                        .toggleMode(),
                                    child: ConstrainedBox(
                                      constraints: BoxConstraints(
                                        minWidth: 48,
                                        minHeight: minControlHeight,
                                      ),
                                      child: Center(
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color:
                                                calcState.mode ==
                                                    CalculatorMode.scientific
                                                ? colorScheme.primary
                                                      .withValues(alpha: 0.14)
                                                : colorScheme.surfaceContainer,
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                            border: Border.all(
                                              color:
                                                  calcState.mode ==
                                                      CalculatorMode.scientific
                                                  ? colorScheme.primary
                                                  : colorScheme.outline
                                                        .withValues(
                                                          alpha: 0.55,
                                                        ),
                                            ),
                                          ),
                                          child: Text(
                                            calcState.mode ==
                                                    CalculatorMode.scientific
                                                ? l10n.modeScientific
                                                : l10n.modeBasic,
                                            maxLines: 1,
                                            softWrap: false,
                                            style: theme.textTheme.labelMedium
                                                ?.copyWith(
                                                  color:
                                                      calcState.mode ==
                                                          CalculatorMode
                                                              .scientific
                                                      ? colorScheme.primary
                                                      : colorScheme.onSurface,
                                                  fontWeight: FontWeight.w800,
                                                  fontSize: 12,
                                                ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          if (calcState.hasMemory)
                            Semantics(
                              excludeSemantics: true,
                              label: l10n.semanticsMemoryActive,
                              child: _DisplayBadge(
                                label: 'M',
                                backgroundColor: colorScheme.primary.withValues(
                                  alpha: 0.14,
                                ),
                                foregroundColor: colorScheme.primary,
                              ),
                            ),
                          if (calcState.hasMemory) const SizedBox(width: 4),
                          if (calcState.mode == CalculatorMode.scientific ||
                              calcState.angleUnit == AngleUnit.radians)
                            Semantics(
                              button: true,
                              excludeSemantics: true,
                              label: calcState.angleUnit == AngleUnit.degrees
                                  ? l10n.keyAngleDegToRad
                                  : l10n.keyAngleRadToDeg,
                              child: Material(
                                type: MaterialType.transparency,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(10),
                                  onTap: () => ref
                                      .read(
                                        calculatorControllerProvider.notifier,
                                      )
                                      .toggleAngleUnit(),
                                  child: ConstrainedBox(
                                    constraints: BoxConstraints(
                                      minWidth: 48,
                                      minHeight: minControlHeight,
                                    ),
                                    child: Center(
                                      child: _DisplayBadge(
                                        label: calcState.angleUnit.label,
                                        backgroundColor:
                                            colorScheme.surfaceContainerHigh,
                                        foregroundColor:
                                            colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  if (secondaryText.isNotEmpty) ...[
                    const SizedBox(width: 6),
                    Flexible(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          reverse: true,
                          child: Text(
                            secondaryText,
                            maxLines: 1,
                            style: AppTypography.numericStyle(
                              fontSize: compact ? 13 : 15,
                              fontWeight: FontWeight.w500,
                              color: colorScheme.onSurfaceVariant,
                              useGoogleFonts: false,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              // Área numérica de resultado y vista previa con liveRegion solo al evaluar o error.
              Expanded(
                child: Semantics(
                  container: true,
                  liveRegion: calcState.justEvaluated || calcState.hasError,
                  readOnly: true,
                  excludeSemantics: true,
                  label: errorMessage.isNotEmpty
                      ? l10n.semanticsError(errorMessage)
                      : l10n.semanticsDisplayResult(primaryDisplay),
                  hint: l10n.semanticsCopyHint,
                  onLongPressHint: l10n.semanticsCopyHint,
                  onLongPress: copyDisplayValue,
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onLongPress: copyDisplayValue,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Expresión / Resultado principal auto-escalable con tabularFigures.
                          Expanded(
                            flex: 3,
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerRight,
                                child: Text(
                                  primaryDisplay,
                                  maxLines: 1,
                                  softWrap: false,
                                  style: AppTypography.numericStyle(
                                    fontSize: compact ? 36 : 48,
                                    fontWeight: FontWeight.w700,
                                    color: colorScheme.onSurface,
                                    height: 1.05,
                                    useGoogleFonts: false,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // Vista previa en vivo o mensaje de error matemático.
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerRight,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: Alignment.centerRight,
                                child: Text(
                                  errorMessage.isNotEmpty
                                      ? errorMessage
                                      : previewFormatted,
                                  maxLines: 1,
                                  softWrap: false,
                                  style: errorMessage.isNotEmpty
                                      ? (theme.textTheme.bodyMedium ??
                                                const TextStyle())
                                            .copyWith(
                                              color: colorScheme.error,
                                              fontWeight: FontWeight.w700,
                                            )
                                      : AppTypography.numericStyle(
                                          fontSize: compact ? 16 : 20,
                                          fontWeight: FontWeight.w500,
                                          color: colorScheme.onSurfaceVariant,
                                          useGoogleFonts: false,
                                        ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DisplayBadge extends StatelessWidget {
  const _DisplayBadge({
    required this.label,
    required this.backgroundColor,
    required this.foregroundColor,
  });

  final String label;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          color: foregroundColor,
          fontWeight: FontWeight.w700,
          fontSize: 11,
        ),
      ),
    );
  }
}
