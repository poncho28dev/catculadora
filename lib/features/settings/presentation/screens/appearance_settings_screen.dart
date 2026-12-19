import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/theme.dart';
import '../providers/settings_providers.dart';

/// Subpantalla dedicada al tema visual (Sistema / Claro / Oscuro),
/// pantalla encendida y rotación de pantalla.
class AppearanceSettingsScreen extends ConsumerWidget {
  const AppearanceSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    final theme = Theme.of(context);

    return PopScope(
      child: Scaffold(
        appBar: AppBar(title: const Text('Apariencia y Pantalla')),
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
                          Text(
                            'Tema de la aplicación',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Elige entre modo claro, oscuro o seguir el tema y la paleta de colores del sistema',
                            style: theme.textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 14),
                          SegmentedButton<AppThemePreference>(
                            key: const ValueKey('settings_theme_segmented'),
                            segments: const <ButtonSegment<AppThemePreference>>[
                              ButtonSegment(
                                value: AppThemePreference.system,
                                label: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text('Sistema'),
                                ),
                                icon: Icon(Icons.brightness_auto_rounded),
                              ),
                              ButtonSegment(
                                value: AppThemePreference.light,
                                label: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text('Claro'),
                                ),
                                icon: Icon(Icons.light_mode_rounded),
                              ),
                              ButtonSegment(
                                value: AppThemePreference.dark,
                                label: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text('Oscuro'),
                                ),
                                icon: Icon(Icons.dark_mode_rounded),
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
                    child: Column(
                      children: [
                        SwitchListTile(
                          key: const ValueKey('settings_keep_screen_on_switch'),
                          title: const Text('Mantener pantalla encendida'),
                          subtitle: const Text(
                            'Evita que la pantalla se apague mientras usas la calculadora',
                          ),
                          value: settings.keepScreenOn,
                          onChanged: controller.setKeepScreenOn,
                        ),
                        const Divider(height: 1),
                        SwitchListTile(
                          key: const ValueKey('settings_allow_rotation_switch'),
                          title: const Text('Permitir girar la pantalla'),
                          subtitle: const Text(
                            'Actívalo para rotar a modo horizontal o desactívalo para fijar en vertical',
                          ),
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
