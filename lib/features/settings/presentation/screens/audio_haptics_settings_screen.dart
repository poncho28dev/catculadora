import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/settings_providers.dart';

/// Subpantalla dedicada a la respuesta háptica y sonidos 100 % offline.
class AudioHapticsSettingsScreen extends ConsumerWidget {
  const AudioHapticsSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);

    return PopScope(
      child: Scaffold(
        appBar: AppBar(title: const Text('Sonido y Vibración')),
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
                          title: const Text('Respuesta háptica'),
                          subtitle: const Text(
                            'Vibración táctil suave al pulsar teclas y controles',
                          ),
                          value: settings.hapticsEnabled,
                          onChanged: controller.setHapticsEnabled,
                        ),
                        const Divider(height: 1),
                        SwitchListTile(
                          key: const ValueKey('settings_sound_switch'),
                          title: const Text('Sonidos offline'),
                          subtitle: const Text(
                            'Efectos suaves en cada tecla y al acariciar al gato sin interrumpir tu música',
                          ),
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
