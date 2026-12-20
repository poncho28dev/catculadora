import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/monetization/pro_policy.dart';
import '../../../../core/theme/theme.dart';
import '../../../pro/pro.dart';
import '../../domain/entities/app_language_preference.dart';
import '../providers/settings_providers.dart';

/// Subpantalla dedicada al tema visual (Sistema / Claro / Oscuro), selector
/// manual de idioma, pantalla encendida y rotación de pantalla.
class AppearanceSettingsScreen extends ConsumerWidget {
  const AppearanceSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return PopScope(
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.settingsAppearanceTitle)),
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
                              l10n.appearanceThemeTitle,
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.appearanceThemeSubtitle,
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 14),
                          SegmentedButton<AppThemePreference>(
                            key: const ValueKey('settings_theme_segmented'),
                            segments: <ButtonSegment<AppThemePreference>>[
                              ButtonSegment(
                                value: AppThemePreference.system,
                                label: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(l10n.themeSystem),
                                ),
                                icon: const Icon(Icons.brightness_auto_rounded),
                              ),
                              ButtonSegment(
                                value: AppThemePreference.light,
                                label: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(l10n.themeLight),
                                ),
                                icon: const Icon(Icons.light_mode_rounded),
                              ),
                              ButtonSegment(
                                value: AppThemePreference.dark,
                                label: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(l10n.themeDark),
                                ),
                                icon: const Icon(Icons.dark_mode_rounded),
                              ),
                            ],
                            selected: <AppThemePreference>{
                              settings.themePreference,
                            },
                            onSelectionChanged: (selection) {
                              if (selection.isNotEmpty) {
                                controller.setThemePreference(selection.first);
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
                          Semantics(
                            header: true,
                            child: Text(
                              l10n.appearanceLanguageTitle,
                              style: theme.textTheme.titleMedium,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.appearanceLanguageSubtitle,
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: AppLanguagePreference.values
                                .map((language) {
                                  final isSelected =
                                      settings.languagePreference == language;
                                  return ChoiceChip(
                                    key: ValueKey(
                                      'language_option_${language.name}',
                                    ),
                                    selected: isSelected,
                                    label: Text(l10n.languageLabel(language)),
                                    onSelected: (_) => controller
                                        .setLanguagePreference(language),
                                  );
                                })
                                .toList(growable: false),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Card(
                    child: Column(
                      children: [
                        Semantics(
                          hint: !settings.isPro
                              ? l10n.semanticsProLocked
                              : null,
                          child: SwitchListTile(
                            key: const ValueKey(
                              'settings_keep_screen_on_switch',
                            ),
                            title: Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(l10n.appearanceKeepScreenOnTitle),
                                if (!settings.isPro)
                                  const ProBadge(compact: true),
                              ],
                            ),
                            subtitle: Text(l10n.appearanceKeepScreenOnSubtitle),
                            value: settings.effectiveKeepScreenOn,
                            onChanged: (enabled) {
                              if (!settings.isPro) {
                                openProUpgradeScreen(
                                  context,
                                  highlightedFeature: ProFeature.keepScreenOn,
                                );
                                return;
                              }
                              controller.setKeepScreenOn(enabled);
                            },
                          ),
                        ),
                        const Divider(height: 1),
                        SwitchListTile(
                          key: const ValueKey('settings_allow_rotation_switch'),
                          title: Text(l10n.appearanceAllowRotationTitle),
                          subtitle: Text(l10n.appearanceAllowRotationSubtitle),
                          value: settings.allowRotation,
                          onChanged: controller.setAllowRotation,
                        ),
                      ],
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
