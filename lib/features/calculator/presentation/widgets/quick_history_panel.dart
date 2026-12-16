import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/theme.dart';
import '../../../cat_companion/presentation/widgets/kawaii_paw_mark.dart';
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
    final sessionFallback = ref.watch(
      calculatorControllerProvider.select((state) => state.recentHistory),
    );
    final groupingStyle = ref.watch(
      settingsControllerProvider.select((s) => s.numberGroupingStyle),
    );
    final professionalMode = ref.watch(
      settingsControllerProvider.select((s) => s.professionalMode),
    );
    final formatter = ref.watch(formatDisplayNumberUseCaseProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final items = persistentAsync.when(
      data: (entries) => entries
          .map((e) => (expression: e.expression, result: e.result))
          .toList(growable: false),
      loading: () => sessionFallback
          .map((e) => (expression: e.expression, result: e.result))
          .toList(growable: false),
      error: (_, _) => sessionFallback
          .map((e) => (expression: e.expression, result: e.result))
          .toList(growable: false),
    );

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
                      'Tus cálculos recientes aparecerán aquí',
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
                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => ref
                      .read(calculatorControllerProvider.notifier)
                      .reuseResult(item.result),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 4,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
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
                );
              },
            ),
    );
  }
}
