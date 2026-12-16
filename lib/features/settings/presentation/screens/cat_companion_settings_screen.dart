import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/theme.dart';
import '../../../cat_companion/data/cat_asset_registry.dart';
import '../../../cat_companion/presentation/widgets/cat_avatar_widget.dart';
import '../providers/settings_providers.dart';

/// Subpantalla dedicada a la mascota interactiva, selección de los 6 colores
/// de gato y el Modo Profesional.
class CatCompanionSettingsScreen extends ConsumerWidget {
  const CatCompanionSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final mascotStatus = settings.professionalMode
        ? 'Oculta (Modo Profesional activo)'
        : '${settings.catAppearance.semanticName} seleccionado';

    return PopScope(
      child: Scaffold(
        appBar: AppBar(title: const Text('Mascota y Color')),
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
                                  color: context.catTheme.displaySurface,
                                  border: Border.all(
                                    color: colorScheme.primary.withValues(
                                      alpha: 0.35,
                                    ),
                                  ),
                                ),
                                padding: const EdgeInsets.all(10),
                                child: const CatAvatarWidget(),
                              ),
                            ),
                            const SizedBox(height: 14),
                          ],
                          Text(
                            'Color de tu gato',
                            textAlign: settings.professionalMode
                                ? TextAlign.start
                                : TextAlign.center,
                            style: theme.textTheme.titleMedium,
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
                                    final isSelected =
                                        settings.catAppearance == coat;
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
                                      label: Text(coat.shortLabel),
                                      onSelected: (_) =>
                                          controller.setCatAppearance(coat),
                                    );
                                  })
                                  .toList(growable: false),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Card(
                    child: SwitchListTile(
                      key: const ValueKey('settings_professional_mode_switch'),
                      title: const Text('Modo Profesional'),
                      subtitle: const Text(
                        'Oculta la mascota y las decoraciones kawaii para una interfaz completamente sobria',
                      ),
                      value: settings.professionalMode,
                      onChanged: controller.setProfessionalMode,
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
