import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/math_engine/models/angle_unit.dart';
import '../../../../core/platform/platform.dart';
import '../../../cat_companion/presentation/widgets/cat_avatar_widget.dart';
import '../../../onboarding/onboarding.dart';
import '../../../pro/pro.dart';
import '../../domain/entities/app_language_preference.dart';
import '../providers/settings_providers.dart';
import 'appearance_settings_screen.dart';
import 'audio_haptics_settings_screen.dart';
import 'calculation_settings_screen.dart';
import 'cat_companion_settings_screen.dart';

/// Menú principal limpio de Ajustes de Catculadora.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({
    this.showBackButton = true,
    this.onReplayTour,
    super.key,
  });

  static const String privacyPolicyUrl =
      'https://poncho28dev.github.io/catculadora/';

  final bool showBackButton;
  final VoidCallback? onReplayTour;

  Future<void> _openPrivacyPolicy(BuildContext context, WidgetRef ref) async {
    final launched = await ref
        .read(externalLinkServiceProvider)
        .openUrl(privacyPolicyUrl);
    if (!launched && context.mounted) {
      await Clipboard.setData(const ClipboardData(text: privacyPolicyUrl));
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(context.l10n.settingsPrivacyCopyFallback),
            behavior: SnackBarBehavior.floating,
            duration: const Duration(milliseconds: 1800),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    final catSubtitle = settings.professionalMode
        ? l10n.settingsCatHiddenSubtitle
        : l10n.catCoatName(settings.catAppearance);

    final themeLabel = l10n.themeLabel(settings.themePreference);
    final appearanceParts = <String>[
      l10n.settingsThemeSummary(themeLabel),
      if (settings.languagePreference != AppLanguagePreference.system)
        l10n.languageLabel(settings.languagePreference),
      if (settings.effectiveKeepScreenOn) l10n.settingsScreenAwakeTag,
      if (!settings.allowRotation) l10n.settingsPortraitOnlyTag,
    ];
    final appearanceSubtitle = appearanceParts.join(' • ');

    final audioSubtitle =
        '${settings.hapticsEnabled ? l10n.settingsHapticsOn : l10n.settingsHapticsOff} • '
        '${settings.anySoundEnabled ? l10n.settingsSoundOn : l10n.settingsSoundOff}';

    final angleLabel = settings.defaultAngleUnit == AngleUnit.degrees
        ? 'DEG'
        : 'RAD';
    final calcSubtitle =
        '$angleLabel • ${settings.effectiveNumberGroupingStyle.label}';

    return PopScope(
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: showBackButton,
          title: Text(l10n.settingsTitle),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    color: settings.isPro
                        ? colorScheme.primary.withValues(alpha: 0.12)
                        : null,
                    child: _SettingsNavTile(
                      tileKey: const ValueKey('settings_nav_pro'),
                      leading: _IconBadge(
                        icon: Icons.workspace_premium_rounded,
                        color: colorScheme.primary,
                      ),
                      title: l10n.settingsProCardTitle,
                      subtitle: settings.isPro
                          ? l10n.settingsProCardActiveSubtitle
                          : l10n.settingsProCardLockedSubtitle,
                      trailingIcon: settings.isPro
                          ? Icons.verified_rounded
                          : Icons.chevron_right_rounded,
                      onTap: () => openProUpgradeScreen(context),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.settingsSectionConfig,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Column(
                      children: [
                        _SettingsNavTile(
                          tileKey: const ValueKey('settings_nav_cat'),
                          leading: settings.professionalMode
                              ? _IconBadge(
                                  icon: Icons.pets_rounded,
                                  color: colorScheme.primary,
                                )
                              : const SizedBox(
                                  width: 40,
                                  height: 40,
                                  child: CatAvatarWidget(
                                    compact: true,
                                    interactive: false,
                                  ),
                                ),
                          title: l10n.settingsCatTitle,
                          subtitle: catSubtitle,
                          onTap: () => _open(
                            context,
                            const CatCompanionSettingsScreen(),
                          ),
                        ),
                        const Divider(height: 1),
                        _SettingsNavTile(
                          tileKey: const ValueKey('settings_nav_appearance'),
                          leading: _IconBadge(
                            icon: Icons.palette_outlined,
                            color: colorScheme.primary,
                          ),
                          title: l10n.settingsAppearanceTitle,
                          subtitle: appearanceSubtitle,
                          onTap: () =>
                              _open(context, const AppearanceSettingsScreen()),
                        ),
                        const Divider(height: 1),
                        _SettingsNavTile(
                          tileKey: const ValueKey('settings_nav_audio'),
                          leading: _IconBadge(
                            icon: Icons.volume_up_outlined,
                            color: colorScheme.primary,
                          ),
                          title: l10n.settingsAudioTitle,
                          subtitle: audioSubtitle,
                          onTap: () => _open(
                            context,
                            const AudioHapticsSettingsScreen(),
                          ),
                        ),
                        const Divider(height: 1),
                        _SettingsNavTile(
                          tileKey: const ValueKey('settings_nav_calculation'),
                          leading: _IconBadge(
                            icon: Icons.calculate_outlined,
                            color: colorScheme.primary,
                          ),
                          title: l10n.settingsCalculationTitle,
                          subtitle: calcSubtitle,
                          onTap: () =>
                              _open(context, const CalculationSettingsScreen()),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.settingsSectionGuidesPrivacy,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    child: Column(
                      children: [
                        _SettingsNavTile(
                          tileKey: const ValueKey('settings_replay_onboarding'),
                          leading: _IconBadge(
                            icon: Icons.auto_awesome_rounded,
                            color: colorScheme.primary,
                          ),
                          title: l10n.settingsReplayOnboardingTitle,
                          subtitle: l10n.settingsReplayOnboardingSubtitle,
                          onTap: () => _open(
                            context,
                            const OnboardingScreen(isReplay: true),
                          ),
                        ),
                        const Divider(height: 1),
                        _SettingsNavTile(
                          tileKey: const ValueKey('settings_replay_tour'),
                          leading: _IconBadge(
                            icon: Icons.tips_and_updates_outlined,
                            color: colorScheme.primary,
                          ),
                          title: l10n.settingsReplayTourTitle,
                          subtitle: l10n.settingsReplayTourSubtitle,
                          onTap: () {
                            controller.resetFeatureTour();
                            if (onReplayTour != null) {
                              onReplayTour!();
                            } else {
                              Navigator.of(context).maybePop();
                            }
                          },
                        ),
                        const Divider(height: 1),
                        _SettingsNavTile(
                          tileKey: const ValueKey('settings_memory_guide'),
                          leading: _IconBadge(
                            icon: Icons.memory_rounded,
                            color: colorScheme.primary,
                          ),
                          title: l10n.settingsMemoryGuideTitle,
                          subtitle: l10n.settingsMemoryGuideSubtitle,
                          onTap: () =>
                              _open(context, const MemoryGuideScreen()),
                        ),
                        const Divider(height: 1),
                        _SettingsNavTile(
                          tileKey: const ValueKey('settings_nav_privacy'),
                          leading: _IconBadge(
                            icon: Icons.privacy_tip_outlined,
                            color: colorScheme.primary,
                          ),
                          title: l10n.settingsPrivacyTitle,
                          subtitle: l10n.settingsPrivacySubtitle,
                          trailingIcon: Icons.open_in_new_rounded,
                          onTap: () => _openPrivacyPolicy(context, ref),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Card(
                    child: ListTile(
                      leading: ExcludeSemantics(
                        child: Icon(
                          Icons.verified_user_outlined,
                          color: colorScheme.primary,
                        ),
                      ),
                      title: Text(l10n.settingsAboutTitle),
                      subtitle: Text(l10n.settingsAboutSubtitle),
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

  void _open(BuildContext context, Widget screen) {
    Navigator.of(
      context,
    ).push<void>(MaterialPageRoute<void>(builder: (_) => screen));
  }
}

class _SettingsNavTile extends StatelessWidget {
  const _SettingsNavTile({
    required this.tileKey,
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailingIcon = Icons.chevron_right_rounded,
  });

  final Key tileKey;
  final Widget leading;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final IconData trailingIcon;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      key: tileKey,
      leading: leading,
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: ExcludeSemantics(child: Icon(trailingIcon)),
      onTap: onTap,
    );
  }
}

class _IconBadge extends StatelessWidget {
  const _IconBadge({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, size: 22, color: color),
      ),
    );
  }
}
