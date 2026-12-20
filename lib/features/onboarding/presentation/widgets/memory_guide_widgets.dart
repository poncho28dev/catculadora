import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';

/// Tarjeta resumen rápida con el significado de `M+`, `M−`, `MR` y `MC`.
class MemoryCheatSheetCard extends StatelessWidget {
  const MemoryCheatSheetCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;
    final items = <({String key, String meaning})>[
      (key: 'M+', meaning: l10n.memoryGuideCheatAdd),
      (key: 'M−', meaning: l10n.memoryGuideCheatSub),
      (key: 'MR', meaning: l10n.memoryGuideCheatRecall),
      (key: 'MC', meaning: l10n.memoryGuideCheatClear),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.memoryGuideCheatSheetTitle,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 10),
            for (final item in items) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      constraints: const BoxConstraints(minWidth: 44),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: colorScheme.primary.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Text(
                        item.key,
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: colorScheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          item.meaning,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Tecla interactiva del simulador de la guía de memoria (`MC`, `MR`, `M+`, `M−`).
class GuideMemoryKeyButton extends StatelessWidget {
  const GuideMemoryKeyButton({
    required this.label,
    required this.semanticLabel,
    required this.highlighted,
    required this.onPressed,
    super.key,
  });

  final String label;
  final String semanticLabel;
  final bool highlighted;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Semantics(
      button: true,
      excludeSemantics: true,
      label: highlighted
          ? '$semanticLabel, ${context.l10n.memoryGuideTapLabel}'
          : semanticLabel,
      child: Material(
        color: highlighted
            ? colorScheme.primary
            : colorScheme.primary.withValues(alpha: 0.13),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: highlighted
                ? colorScheme.primary
                : colorScheme.outline.withValues(alpha: 0.75),
            width: highlighted ? 2.2 : 1.2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: highlighted
                            ? colorScheme.onPrimary
                            : colorScheme.onSurface,
                      ),
                    ),
                    if (highlighted)
                      Text(
                        context.l10n.memoryGuideTapLabel,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: colorScheme.onPrimary.withValues(alpha: 0.9),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
