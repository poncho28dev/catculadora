import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/theme.dart';
import '../../../cat_companion/presentation/widgets/kawaii_paw_mark.dart';
import '../../../history/domain/entities/history_entry.dart';
import '../../../history/presentation/providers/history_providers.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../providers/calculator_controller.dart';

/// Panel contextual de historial rápido para modo horizontal, plegables y
/// tablets, sincronizado con el historial persistente local.
class QuickHistoryPanel extends ConsumerWidget {
  const QuickHistoryPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final persistentAsync = ref.watch(historyControllerProvider);
    final groupingStyle = ref.watch(
      settingsControllerProvider.select((s) => s.effectiveNumberGroupingStyle),
    );
    final professionalMode = ref.watch(
      settingsControllerProvider.select((s) => s.professionalMode),
    );
    final formatter = ref.watch(formatDisplayNumberUseCaseProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    // Nunca mostrar copias de operaciones eliminadas durante una recarga.
    final items = persistentAsync.asData?.value ?? const <HistoryEntry>[];

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorScheme.outline.withValues(alpha: 0.3)),
      ),
      child: items.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!professionalMode) ...[
                      KawaiiPawMark(
                        size: 26,
                        angle: -0.14,
                        color: colorScheme.primary.withValues(alpha: 0.35),
                      ),
                      const SizedBox(height: 6),
                    ],
                    Text(
                      persistentAsync.hasError
                          ? l10n.historyLoadErrorShort
                          : persistentAsync.isLoading
                          ? l10n.historyLoading
                          : l10n.historyQuickEmpty,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              itemCount: items.length,
              separatorBuilder: (_, _) => Divider(
                height: 8,
                color: colorScheme.outline.withValues(alpha: 0.2),
              ),
              itemBuilder: (context, index) {
                final item = items[index];
                final displayValue = formatter(
                  item.result,
                  style: groupingStyle,
                );
                return Semantics(
                  button: true,
                  excludeSemantics: true,
                  label: item.hasNote
                      ? '${item.note}: ${item.expression} = $displayValue'
                      : '${item.expression} = $displayValue',
                  hint: l10n.historyReuseResultHint,
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => ref
                          .read(calculatorControllerProvider.notifier)
                          .reuseResult(
                            item.result,
                            exactValue: item.exactValue,
                            origin: item.origin,
                          ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 48),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 6,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              if (item.hasNote)
                                Text(
                                  item.note!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelMedium?.copyWith(
                                    color: colorScheme.primary,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 11.5,
                                  ),
                                ),
                              Text(
                                item.expression,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.numericStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                  color: colorScheme.onSurfaceVariant,
                                  useGoogleFonts: false,
                                ),
                              ),
                              Text(
                                '= $displayValue',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTypography.numericStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: colorScheme.onSurface,
                                  useGoogleFonts: false,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
