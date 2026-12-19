import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/monetization/pro_policy.dart';
import '../../../../core/theme/theme.dart';
import '../../../calculator/presentation/providers/calculator_controller.dart';
import '../../../cat_companion/presentation/widgets/kawaii_paw_mark.dart';
import '../../../pro/pro.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../domain/entities/history_entry.dart';
import '../providers/history_providers.dart';

/// Pantalla de historial persistente local con búsqueda instantánea y
/// reutilización directa en la calculadora.
class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({
    this.onEntryReused,
    this.showBackButton = true,
    super.key,
  });

  final VoidCallback? onEntryReused;
  final bool showBackButton;

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _searchController.text = ref.read(historySearchQueryProvider);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final entriesAsync = ref.watch(historyControllerProvider);
    final query = ref.watch(historySearchQueryProvider);
    final isPro = ref.watch(settingsControllerProvider.select((s) => s.isPro));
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

    return PopScope(
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: widget.showBackButton,
          title: Text(l10n.historyTitle),
          actions: [
            IconButton(
              key: const ValueKey('clear_history_button'),
              tooltip: l10n.historyClearTooltip,
              icon: const Icon(Icons.delete_sweep_rounded),
              onPressed: () => _confirmClearHistory(context),
            ),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                child: Column(
                  children: [
                    if (isPro)
                      TextField(
                        key: const ValueKey('history_search_field'),
                        controller: _searchController,
                        onChanged: (value) => ref
                            .read(historySearchQueryProvider.notifier)
                            .setQuery(value),
                        decoration: InputDecoration(
                          hintText: l10n.historySearchHint,
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: query.isEmpty
                              ? null
                              : IconButton(
                                  tooltip: l10n.historyClearSearchTooltip,
                                  icon: const Icon(Icons.close_rounded),
                                  onPressed: () {
                                    _searchController.clear();
                                    ref
                                        .read(
                                          historySearchQueryProvider.notifier,
                                        )
                                        .clear();
                                  },
                                ),
                          filled: true,
                          fillColor: colorScheme.surfaceContainerLowest,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(
                              color: colorScheme.outline.withValues(alpha: 0.4),
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide(
                              color: colorScheme.outline.withValues(
                                alpha: 0.35,
                              ),
                            ),
                          ),
                        ),
                      )
                    else
                      Material(
                        key: const ValueKey('history_pro_search_gate'),
                        color: colorScheme.surfaceContainerLowest,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                          side: BorderSide(
                            color: colorScheme.outline.withValues(alpha: 0.35),
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () => openProUpgradeScreen(
                            context,
                            highlightedFeature:
                                ProFeature.unlimitedHistoryAndSearch,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.search_rounded,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    l10n.historyProSearchLockedHint,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const ProBadge(compact: true),
                              ],
                            ),
                          ),
                        ),
                      ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: entriesAsync.when(
                        loading: () =>
                            const Center(child: CircularProgressIndicator()),
                        error: (error, _) => Center(
                          child: Text(
                            l10n.historyLoadError,
                            style: theme.textTheme.bodyLarge,
                          ),
                        ),
                        data: (entries) {
                          if (entries.isEmpty) {
                            return Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (!professionalMode) ...[
                                    KawaiiPawMark(
                                      size: 40,
                                      angle: -0.14,
                                      color: colorScheme.primary.withValues(
                                        alpha: 0.35,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                  ],
                                  Text(
                                    query.isEmpty
                                        ? l10n.historyEmpty
                                        : l10n.historyNoMatches(query),
                                    textAlign: TextAlign.center,
                                    style: theme.textTheme.bodyLarge?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }

                          final visibleEntries = isPro
                              ? entries
                              : entries
                                    .take(ProPolicy.freeHistoryLimit)
                                    .toList(growable: false);
                          final hasHiddenEntries =
                              !isPro &&
                              entries.length > ProPolicy.freeHistoryLimit;

                          return ListView.separated(
                            itemCount:
                                visibleEntries.length +
                                (hasHiddenEntries ? 1 : 0),
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 10),
                            itemBuilder: (context, index) {
                              if (hasHiddenEntries &&
                                  index == visibleEntries.length) {
                                return Card(
                                  key: const ValueKey(
                                    'history_free_limit_banner',
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            l10n.historyFreeLimitBanner(
                                              ProPolicy.freeHistoryLimit,
                                            ),
                                            style: theme.textTheme.bodyMedium,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        FilledButton.tonal(
                                          onPressed: () => openProUpgradeScreen(
                                            context,
                                            highlightedFeature: ProFeature
                                                .unlimitedHistoryAndSearch,
                                          ),
                                          child: Text(
                                            l10n.historyUnlockProAction,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }
                              final entry = visibleEntries[index];
                              return _HistoryEntryCard(
                                entry: entry,
                                formattedResult: formatter(
                                  entry.result,
                                  style: groupingStyle,
                                ),
                                onTapResult: () => _reuseResult(entry),
                                onReuseExpression: () =>
                                    _reuseExpression(entry),
                                onDelete: () => ref
                                    .read(historyControllerProvider.notifier)
                                    .deleteEntry(entry.id),
                              );
                            },
                          );
                        },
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

  void _reuseResult(HistoryEntry entry) {
    ref.read(calculatorControllerProvider.notifier).reuseResult(entry.result);
    if (widget.onEntryReused != null) {
      widget.onEntryReused!();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  void _reuseExpression(HistoryEntry entry) {
    ref
        .read(calculatorControllerProvider.notifier)
        .reuseExpression(entry.expression);
    if (widget.onEntryReused != null) {
      widget.onEntryReused!();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    }
  }

  Future<void> _confirmClearHistory(BuildContext context) async {
    final l10n = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.historyClearDialogTitle),
        content: Text(l10n.historyClearDialogContent),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.historyClearConfirm),
          ),
        ],
      ),
    );

    if (confirmed ?? false) {
      if (!mounted) return;
      _searchController.clear();
      ref.read(historySearchQueryProvider.notifier).clear();
      await ref.read(historyControllerProvider.notifier).clearAll();
    }
  }
}

class _HistoryEntryCard extends StatelessWidget {
  const _HistoryEntryCard({
    required this.entry,
    required this.formattedResult,
    required this.onTapResult,
    required this.onReuseExpression,
    required this.onDelete,
  });

  final HistoryEntry entry;
  final String formattedResult;
  final VoidCallback onTapResult;
  final VoidCallback onReuseExpression;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Dismissible(
      key: ValueKey('history_entry_${entry.id}'),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(Icons.delete_rounded, color: colorScheme.onErrorContainer),
      ),
      child: Material(
        color: colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(20),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTapResult,
          onLongPress: onReuseExpression,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerHigh,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        entry.angleUnit.label,
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _formatTimestamp(entry.createdAt),
                        style: theme.textTheme.labelMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: context.l10n.historyReuseExpressionTooltip,
                      icon: const Icon(Icons.replay_rounded, size: 18),
                      onPressed: onReuseExpression,
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: context.l10n.historyDeleteEntryTooltip,
                      icon: const Icon(Icons.close_rounded, size: 18),
                      onPressed: onDelete,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  entry.expression,
                  textAlign: TextAlign.right,
                  style: AppTypography.numericStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: colorScheme.onSurfaceVariant,
                    useGoogleFonts: false,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '= $formattedResult',
                  textAlign: TextAlign.right,
                  style: AppTypography.numericStyle(
                    fontSize: 22,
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
    );
  }

  String _formatTimestamp(DateTime dt) {
    final day = dt.day.toString().padLeft(2, '0');
    final month = dt.month.toString().padLeft(2, '0');
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$day/$month/${dt.year} · $hour:$minute';
  }
}
