import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/theme.dart';

/// Tarjeta ilustrativa del Paso 2 que muestra las capacidades clave de
/// Catculadora: precisión decimal, modo científico, memoria e historial local.
class OnboardingFeaturesPreview extends StatelessWidget {
  const OnboardingFeaturesPreview({required this.compact, super.key});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final catTheme = context.catTheme;
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Container(
      constraints: const BoxConstraints(maxWidth: 380),
      padding: EdgeInsets.all(compact ? 12 : 16),
      decoration: BoxDecoration(
        color: catTheme.displaySurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colorScheme.outline.withValues(alpha: 0.45)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Encabezado simulado de modo + memoria
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primary.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    l10n.onboardingPreviewModes,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'DEG',
                style: AppTypography.numericStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurfaceVariant,
                  useGoogleFonts: false,
                ),
              ),
            ],
          ),
          SizedBox(height: compact ? 8 : 12),
          // Vista previa numérica tabular exacta
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: 14,
              vertical: compact ? 8 : 12,
            ),
            decoration: BoxDecoration(
              color: colorScheme.surface.withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'sin(30) + 0.1 + 0.2',
                  style: AppTypography.numericStyle(
                    fontSize: compact ? 13 : 15,
                    color: colorScheme.onSurfaceVariant,
                    useGoogleFonts: false,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '= 0.8',
                  style: AppTypography.numericStyle(
                    fontSize: compact ? 22 : 28,
                    fontWeight: FontWeight.w700,
                    color: colorScheme.primary,
                    useGoogleFonts: false,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ExcludeSemantics(
                      child: Icon(
                        Icons.sticky_note_2_outlined,
                        size: 13,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        l10n.onboardingPreviewNoteSample,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w700,
                          fontSize: 11.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: compact ? 8 : 12),
          // 3 filas cortas de capacidades reales
          _CapabilityRow(
            icon: Icons.functions_rounded,
            title: l10n.onboardingCapScientificTitle,
            detail: l10n.onboardingCapScientificDetail,
          ),
          SizedBox(height: compact ? 6 : 8),
          _CapabilityRow(
            icon: Icons.memory_rounded,
            title: l10n.onboardingCapMemoryTitle,
            detail: l10n.onboardingCapMemoryDetail,
          ),
          SizedBox(height: compact ? 6 : 8),
          _CapabilityRow(
            icon: Icons.history_rounded,
            title: l10n.onboardingCapHistoryTitle,
            detail: l10n.onboardingCapHistoryDetail,
          ),
        ],
      ),
    );
  }
}

class _CapabilityRow extends StatelessWidget {
  const _CapabilityRow({
    required this.icon,
    required this.title,
    required this.detail,
  });

  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 17, color: colorScheme.primary),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                detail,
                style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12.5),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
