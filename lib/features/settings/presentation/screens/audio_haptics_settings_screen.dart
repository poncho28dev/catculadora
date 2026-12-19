import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../providers/settings_providers.dart';

/// Subpantalla dedicada a la respuesta háptica y sonidos 100 % offline.
class AudioHapticsSettingsScreen extends ConsumerWidget {
  const AudioHapticsSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    final l10n = context.l10n;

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
