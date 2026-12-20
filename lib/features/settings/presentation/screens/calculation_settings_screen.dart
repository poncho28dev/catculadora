import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/math_engine/models/angle_unit.dart';
import '../../../../core/monetization/pro_policy.dart';
import '../../../../core/theme/theme.dart';
import '../../../calculator/presentation/providers/calculator_controller.dart';
import '../../../pro/pro.dart';
import '../../domain/entities/number_grouping_style.dart';
import '../providers/settings_providers.dart';

/// Subpantalla dedicada a la unidad angular por defecto y al formato numérico
/// configurable (separador de miles y símbolo decimal).
class CalculationSettingsScreen extends ConsumerWidget {
  const CalculationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    final formatter = ref.watch(formatDisplayNumberUseCaseProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    final activeGroupingStyle = settings.effectiveNumberGroupingStyle;
    final formattedSample = formatter('1234567.89', style: activeGroupingStyle);

    return PopScope(
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.settingsCalculationTitle)),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              l10n.calcAngleUnitTitle,
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.calcAngleUnitSubtitle,
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 12),
                          SegmentedButton<AngleUnit>(
                            key: const ValueKey('settings_angle_segmented'),
                            segments: <ButtonSegment<AngleUnit>>[
                              ButtonSegment(
                                value: AngleUnit.degrees,
                                label: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(l10n.calcAngleDegrees),
                                ),
                              ),
                              ButtonSegment(
                                value: AngleUnit.radians,
                                label: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(l10n.calcAngleRadians),
                                ),
                              ),
                            ],
                            selected: <AngleUnit>{settings.defaultAngleUnit},
                            onSelectionChanged: (selection) {
                              if (selection.isNotEmpty) {
                                controller.setDefaultAngleUnit(selection.first);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Semantics(
                                header: true,
                                child: Text(
                                  l10n.calcNumberFormatTitle,
                                  style: theme.textTheme.titleMedium,
                                ),
                              ),
                              if (!settings.isPro)
                                const ProBadge(compact: true),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: colorScheme.surfaceContainerLowest,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: colorScheme.outline.withValues(
                                      alpha: 0.65,
                                    ),
                                  ),
                                ),
                                child: Text(
                                  formattedSample,
                                  key: const ValueKey(
                                    'grouping_sample_preview',
                                  ),
                                  style: AppTypography.numericStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: colorScheme.primary,
                                    useGoogleFonts: false,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            l10n.groupingDescription(activeGroupingStyle),
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: NumberGroupingStyle.values
                                .map((style) {
                                  final isLocked =
                                      !settings.isPro &&
                                      !ProPolicy.isGroupingStyleFree(style);
                                  return ChoiceChip(
                                    key: ValueKey(
                                      'grouping_style_${style.name}',
                                    ),
                                    selected: activeGroupingStyle == style,
                                    label: Semantics(
                                      label: isLocked
                                          ? '${l10n.groupingDescription(style)}, ${l10n.semanticsProLocked}'
                                          : l10n.groupingDescription(style),
                                      excludeSemantics: true,
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            style.label,
                                            style: AppTypography.numericStyle(
                                              fontSize: 13,
                                              color: colorScheme.onSurface,
                                              useGoogleFonts: false,
                                            ),
                                          ),
                                          if (isLocked) ...[
                                            const SizedBox(width: 4),
                                            Icon(
                                              Icons.lock_outline_rounded,
                                              size: 13,
                                              color: colorScheme.primary,
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                                    onSelected: (_) {
                                      if (isLocked) {
                                        openProUpgradeScreen(
                                          context,
                                          highlightedFeature:
                                              ProFeature.numberGroupingStyles,
                                        );
                                        return;
                                      }
                                      controller.setNumberGroupingStyle(style);
                                    },
                                  );
                                })
                                .toList(growable: false),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
