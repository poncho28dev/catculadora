import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/platform/platform.dart';
import '../../../../core/theme/theme.dart';
import '../../../cat_companion/presentation/widgets/cat_avatar_widget.dart';
import '../../../settings/presentation/providers/settings_providers.dart';

/// Panel interactivo del Paso 3 con opciones 100 % gratuitas que el usuario
/// puede ajustar en vivo sin ningún bloqueo Pro: tema visual, sonido de
/// teclas, sonido del gato y Modo Profesional.
class OnboardingPersonalizePanel extends ConsumerWidget {
  const OnboardingPersonalizePanel({
    required this.showCatPreview,
    required this.compact,
    super.key,
  });

  final bool showCatPreview;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    final haptics = ref.read(hapticServiceProvider);
    final sound = ref.read(soundServiceProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final catTheme = context.catTheme;
    final l10n = context.l10n;

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: Material(
        color: catTheme.displaySurface,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: BorderSide(color: colorScheme.outline.withValues(alpha: 0.45)),
        ),
        child: Padding(
          padding: EdgeInsets.all(compact ? 12 : 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showCatPreview && !settings.professionalMode) ...[
                Center(
                  child: SizedBox(
                    width: compact ? 68 : 84,
                    height: compact ? 68 : 84,
                    child: const CatAvatarWidget(),
                  ),
                ),
                SizedBox(height: compact ? 8 : 10),
              ],
              Text(
                l10n.appearanceThemeTitle,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              SegmentedButton<AppThemePreference>(
                key: const ValueKey('onboarding_theme_segmented'),
                showSelectedIcon: false,
                segments: <ButtonSegment<AppThemePreference>>[
                  ButtonSegment(
                    value: AppThemePreference.system,
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(l10n.themeSystem),
                    ),
                    icon: const Icon(Icons.brightness_auto_rounded, size: 18),
                  ),
                  ButtonSegment(
                    value: AppThemePreference.light,
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(l10n.themeLight),
                    ),
                    icon: const Icon(Icons.light_mode_rounded, size: 18),
                  ),
                  ButtonSegment(
                    value: AppThemePreference.dark,
                    label: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(l10n.themeDark),
                    ),
                    icon: const Icon(Icons.dark_mode_rounded, size: 18),
                  ),
                ],
                selected: <AppThemePreference>{settings.themePreference},
                onSelectionChanged: (selection) {
                  if (selection.isNotEmpty) {
                    haptics.trigger(
                      CatHapticType.digit,
                      enabled: settings.hapticsEnabled,
                    );
                    controller.setThemePreference(selection.first);
                  }
                },
              ),
              SizedBox(height: compact ? 4 : 8),
              SwitchListTile(
                key: const ValueKey('onboarding_sound_switch'),
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(
                  l10n.onboardingKeySoundsTitle,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  l10n.onboardingKeySoundsSubtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                ),
                value: settings.soundEnabled,
                onChanged: (value) {
                  haptics.trigger(
                    CatHapticType.digit,
                    enabled: settings.hapticsEnabled,
                  );
                  controller.setSoundEnabled(value);
                  if (value) {
                    unawaited(
                      sound.play(
                        CatSoundEffect.forKeyStyle(
                          settings.effectiveKeySoundStyle,
                        ),
                        enabled: true,
                      ),
                    );
                  }
                },
              ),
              const Divider(height: 1),
              SwitchListTile(
                key: const ValueKey('onboarding_cat_sound_switch'),
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(
                  l10n.audioCatSoundTitle,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  l10n.audioCatSoundSubtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                ),
                value: settings.catSoundEnabled,
                onChanged: (value) {
                  haptics.trigger(
                    CatHapticType.digit,
                    enabled: settings.hapticsEnabled,
                  );
                  controller.setCatSoundEnabled(value);
                  if (value) {
                    unawaited(
                      sound.play(CatSoundEffect.catPurr, enabled: true),
                    );
                  }
                },
              ),
              const Divider(height: 1),
              SwitchListTile(
                key: const ValueKey('onboarding_professional_mode_switch'),
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(
                  l10n.catSettingsProModeTitle,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  l10n.catSettingsProModeSubtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
                ),
                value: settings.professionalMode,
                onChanged: (value) {
                  haptics.trigger(
                    CatHapticType.digit,
                    enabled: settings.hapticsEnabled,
                  );
                  controller.setProfessionalMode(value);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
