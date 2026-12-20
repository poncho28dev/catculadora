import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/theme.dart';
import '../../../cat_companion/data/cat_asset_registry.dart';
import '../../../cat_companion/domain/entities/cat_mood.dart';
import '../../../cat_companion/presentation/providers/cat_companion_providers.dart';
import '../../../cat_companion/presentation/widgets/cat_avatar_widget.dart';
import '../../../pro/pro.dart';
import '../providers/settings_providers.dart';

/// Subpantalla dedicada a la mascota interactiva, selección de los 6 colores
/// de gato (con vista previa interactiva para pelajes Pro), guía y control de
/// sus 5 estados emocionales y Modo Profesional.
class CatCompanionSettingsScreen extends ConsumerStatefulWidget {
  const CatCompanionSettingsScreen({super.key});

  @override
  ConsumerState<CatCompanionSettingsScreen> createState() =>
      _CatCompanionSettingsScreenState();
}

class _CatCompanionSettingsScreenState
    extends ConsumerState<CatCompanionSettingsScreen> {
  CatAppearance? _previewCoat;

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    final registry = ref.watch(catAssetRegistryProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final catTheme = context.catTheme;
    final l10n = context.l10n;

    final activePreview = settings.isPro ? null : _previewCoat;
    final displayedCoat = activePreview ?? settings.catAppearance;

    final mascotStatus = settings.professionalMode
        ? l10n.catSettingsHiddenStatus
        : activePreview != null
        ? l10n.proPreviewCatTitle(l10n.catCoatName(activePreview))
        : l10n.catSettingsSelectedStatus(
            l10n.catCoatName(settings.catAppearance),
          );

    return PopScope(
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.settingsCatTitle)),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (!settings.professionalMode) ...[
                            Center(
                              child: Container(
                                width: 112,
                                height: 112,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: catTheme.displaySurface,
                                  border: Border.all(
                                    color: colorScheme.primary.withValues(
                                      alpha: 0.35,
                                    ),
                                  ),
                                ),
                                padding: const EdgeInsets.all(10),
                                child: CatAvatarWidget(
                                  previewAppearance: activePreview,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                          ],
                          Semantics(
                            header: true,
                            child: Text(
                              l10n.catSettingsColorTitle,
                              textAlign: settings.professionalMode
                                  ? TextAlign.start
                                  : TextAlign.center,
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            mascotStatus,
                            textAlign: settings.professionalMode
                                ? TextAlign.start
                                : TextAlign.center,
                            style: theme.textTheme.bodyMedium,
                          ),
                          if (!settings.professionalMode) ...[
                            const SizedBox(height: 16),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              alignment: WrapAlignment.center,
                              children: CatAppearance.values
                                  .map((coat) {
                                    final palette = CatAssetRegistry.paletteFor(
                                      coat,
                                    );
                                    final isSelected = displayedCoat == coat;
                                    final isLocked =
                                        !settings.isPro &&
                                        !ProPolicy.isCatCoatFree(coat);
                                    return ChoiceChip(
                                      key: ValueKey('cat_color_${coat.name}'),
                                      selected: isSelected,
                                      avatar: Container(
                                        width: 16,
                                        height: 16,
                                        decoration: BoxDecoration(
                                          color: palette.swatchColor,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: colorScheme.outline,
                                          ),
                                        ),
                                      ),
                                      label: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(l10n.catCoatShort(coat)),
                                          if (isLocked) ...[
                                            const SizedBox(width: 4),
                                            Icon(
                                              Icons.lock_outline_rounded,
                                              size: 13,
                                              color: colorScheme.primary,
                                              semanticLabel:
                                                  l10n.semanticsProLocked,
                                            ),
                                          ],
                                        ],
                                      ),
                                      onSelected: (_) {
                                        if (isLocked) {
                                          setState(() => _previewCoat = coat);
                                          return;
                                        }
                                        setState(() => _previewCoat = null);
                                        controller.setCatAppearance(coat);
                                      },
                                    );
                                  })
                                  .toList(growable: false),
                            ),
                            if (activePreview != null) ...[
                              const SizedBox(height: 14),
                              ProPreviewBanner(
                                key: const ValueKey('cat_pro_preview_banner'),
                                unlockButtonKey: const ValueKey(
                                  'cat_pro_preview_unlock_button',
                                ),
                                title: l10n.proPreviewCatTitle(
                                  l10n.catCoatName(activePreview),
                                ),
                                onUnlock: () => openProUpgradeScreen(
                                  context,
                                  highlightedFeature: ProFeature.extraCatCoats,
                                ),
                              ),
                            ],
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Card(
                    child: SwitchListTile(
                      key: const ValueKey('settings_professional_mode_switch'),
                      title: Text(l10n.catSettingsProModeTitle),
                      subtitle: Text(l10n.catSettingsProModeSubtitle),
                      value: settings.professionalMode,
                      onChanged: controller.setProfessionalMode,
                    ),
                  ),
                  if (!settings.professionalMode) ...[
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: Text(
                              l10n.catSettingsMoodsSectionTitle,
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                        ),
                        if (!settings.isPro) const ProBadge(),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Card(
                      key: const ValueKey('cat_moods_guide_card'),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          SwitchListTile(
                            key: const ValueKey('cat_moods_toggle_all'),
                            title: Text(l10n.catSettingsReactiveMoodsTitle),
                            subtitle: Text(
                              settings.allReactiveCatMoodsEnabled
                                  ? l10n.catSettingsReactiveAllOn(
                                      CatMood.reactiveMoods.length,
                                      CatMood.reactiveMoods.length,
                                    )
                                  : !settings.anyReactiveCatMoodEnabled
                                  ? l10n.catSettingsReactiveAllOff
                                  : l10n.catSettingsReactivePartial(
                                      settings.enabledReactiveCatMoodCount,
                                      CatMood.reactiveMoods.length,
                                    ),
                            ),
                            value: settings.anyReactiveCatMoodEnabled,
                            onChanged: (enabled) {
                              if (!settings.isPro) {
                                openProUpgradeScreen(
                                  context,
                                  highlightedFeature:
                                      ProFeature.catMoodControls,
                                );
                                return;
                              }
                              controller.setAllReactiveCatMoodsEnabled(enabled);
                            },
                          ),
                          const Divider(height: 1),
                          for (var i = 0; i < CatMood.values.length; i++) ...[
                            _CatMoodGuideRow(
                              mood: CatMood.values[i],
                              isEnabled: settings.isCatMoodEnabled(
                                CatMood.values[i],
                              ),
                              isProLocked:
                                  !settings.isPro &&
                                  !CatMood.values[i].isBaseMood,
                              onChanged: CatMood.values[i].isBaseMood
                                  ? null
                                  : (enabled) {
                                      if (!settings.isPro) {
                                        openProUpgradeScreen(
                                          context,
                                          highlightedFeature:
                                              ProFeature.catMoodControls,
                                        );
                                        return;
                                      }
                                      controller.setCatMoodEnabled(
                                        CatMood.values[i],
                                        enabled,
                                      );
                                    },
                              svgMarkup: registry.buildFallbackSvg(
                                appearance: displayedCoat,
                                mood: CatMood.values[i],
                                theme: catTheme,
                                accentColor: colorScheme.primary,
                                errorColor: colorScheme.error,
                              ),
                              badgeBackground: catTheme.displaySurface,
                              badgeBorderColor: colorScheme.primary.withValues(
                                alpha: 0.28,
                              ),
                            ),
                            if (i < CatMood.values.length - 1)
                              const Divider(height: 1),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CatMoodGuideRow extends StatelessWidget {
  const _CatMoodGuideRow({
    required this.mood,
    required this.isEnabled,
    required this.isProLocked,
    required this.onChanged,
    required this.svgMarkup,
    required this.badgeBackground,
    required this.badgeBorderColor,
  });

  final CatMood mood;
  final bool isEnabled;
  final bool isProLocked;
  final ValueChanged<bool>? onChanged;
  final String svgMarkup;
  final Color badgeBackground;
  final Color badgeBorderColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;
    final moodTitle = l10n.catMoodTitle(mood);

    final content = Padding(
      key: ValueKey('cat_mood_guide_${mood.name}'),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          AnimatedOpacity(
            opacity: isEnabled ? 1 : 0.45,
            duration: const Duration(milliseconds: 180),
            child: Container(
              width: 56,
              height: 56,
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: badgeBackground,
                border: Border.all(color: badgeBorderColor),
              ),
              child: SvgPicture.string(svgMarkup, excludeFromSemantics: true),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  moodTitle,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.catMoodDescription(mood),
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (mood.isBaseMood)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                l10n.catSettingsBaseBadge,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSecondaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          else if (isProLocked)
            Icon(
              Icons.lock_outline_rounded,
              key: ValueKey('cat_mood_lock_${mood.name}'),
              size: 20,
              color: colorScheme.primary,
              semanticLabel: l10n.semanticsProLocked,
            )
          else
            Switch(
              key: ValueKey('cat_mood_switch_${mood.name}'),
              value: isEnabled,
              onChanged: onChanged,
            ),
        ],
      ),
    );

    if (onChanged == null) {
      return content;
    }

    return MergeSemantics(
      child: Semantics(
        hint: isProLocked ? l10n.semanticsProLocked : null,
        child: InkWell(onTap: () => onChanged!(!isEnabled), child: content),
      ),
    );
  }
}
