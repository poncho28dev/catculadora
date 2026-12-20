import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/platform/platform.dart';
import '../../../pro/pro.dart';
import '../providers/settings_providers.dart';

/// Subpantalla dedicada a la respuesta háptica, sonidos 100 % offline y
/// estilos de sonido de teclas (con muestra en vivo para estilos Pro).
class AudioHapticsSettingsScreen extends ConsumerStatefulWidget {
  const AudioHapticsSettingsScreen({super.key});

  @override
  ConsumerState<AudioHapticsSettingsScreen> createState() =>
      _AudioHapticsSettingsScreenState();
}

class _AudioHapticsSettingsScreenState
    extends ConsumerState<AudioHapticsSettingsScreen> {
  KeySoundStyle? _previewStyle;

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;

    final activePreview = settings.isPro ? null : _previewStyle;
    final displayedStyle = activePreview ?? settings.effectiveKeySoundStyle;

    return PopScope(
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.settingsAudioTitle)),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Column(
                      children: [
                        SwitchListTile(
                          key: const ValueKey('settings_haptics_switch'),
                          title: Text(l10n.audioHapticsTitle),
                          subtitle: Text(l10n.audioHapticsSubtitle),
                          value: settings.hapticsEnabled,
                          onChanged: controller.setHapticsEnabled,
                        ),
                        const Divider(height: 1),
                        SwitchListTile(
                          key: const ValueKey('settings_sound_switch'),
                          title: Text(l10n.audioSoundTitle),
                          subtitle: Text(l10n.audioSoundSubtitle),
                          value: settings.soundEnabled,
                          onChanged: controller.setSoundEnabled,
                        ),
                        const Divider(height: 1),
                        SwitchListTile(
                          key: const ValueKey('settings_cat_sound_switch'),
                          title: Text(l10n.audioCatSoundTitle),
                          subtitle: Text(l10n.audioCatSoundSubtitle),
                          value: settings.catSoundEnabled,
                          onChanged: controller.setCatSoundEnabled,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Semantics(
                                  header: true,
                                  child: Text(
                                    l10n.audioKeySoundStyleTitle,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                ),
                              ),
                              if (!settings.isPro) const ProBadge(),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            l10n.audioKeySoundStyleSubtitle,
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: KeySoundStyle.values
                                .map((style) {
                                  final isLocked =
                                      !settings.isPro &&
                                      !ProPolicy.isKeySoundStyleFree(style);
                                  final isSelected = displayedStyle == style;
                                  return ChoiceChip(
                                    key: ValueKey(
                                      'key_sound_style_${style.name}',
                                    ),
                                    selected: isSelected,
                                    label: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(l10n.keySoundLabel(style)),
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
                                      // Siempre reproduce la muestra real 100 % offline.
                                      unawaited(
                                        ref
                                            .read(soundServiceProvider)
                                            .play(
                                              CatSoundEffect.forKeyStyle(style),
                                              enabled: true,
                                            ),
                                      );
                                      if (isLocked) {
                                        setState(() => _previewStyle = style);
                                        return;
                                      }
                                      setState(() => _previewStyle = null);
                                      controller.setKeySoundStyle(style);
                                    },
                                  );
                                })
                                .toList(growable: false),
                          ),
                          if (activePreview != null) ...[
                            const SizedBox(height: 14),
                            ProPreviewBanner(
                              key: const ValueKey('sound_pro_preview_banner'),
                              unlockButtonKey: const ValueKey(
                                'sound_pro_preview_unlock_button',
                              ),
                              title: l10n.proPreviewSoundTitle(
                                l10n.keySoundLabel(activePreview),
                              ),
                              onUnlock: () => openProUpgradeScreen(
                                context,
                                highlightedFeature: ProFeature.keySoundStyles,
                              ),
                            ),
                          ],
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
