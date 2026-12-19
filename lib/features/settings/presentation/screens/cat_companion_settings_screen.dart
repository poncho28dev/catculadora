import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/theme/theme.dart';
import '../../../cat_companion/data/cat_asset_registry.dart';
import '../../../cat_companion/domain/entities/cat_mood.dart';
import '../../../cat_companion/presentation/providers/cat_companion_providers.dart';
import '../../../cat_companion/presentation/widgets/cat_avatar_widget.dart';
import '../providers/settings_providers.dart';

/// Subpantalla dedicada a la mascota interactiva, selección de los 6 colores
/// de gato, guía visual de sus 5 estados emocionales y Modo Profesional.
class CatCompanionSettingsScreen extends ConsumerWidget {
  const CatCompanionSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsControllerProvider);
    final controller = ref.read(settingsControllerProvider.notifier);
    final registry = ref.watch(catAssetRegistryProvider);
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final catTheme = context.catTheme;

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
                                  color: catTheme.displaySurface,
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
                  if (!settings.professionalMode) ...[
                    const SizedBox(height: 18),
                    Text(
                      'Estados de tu gato',
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 8),
                    Card(
                      key: const ValueKey('cat_moods_guide_card'),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          SwitchListTile(
                            key: const ValueKey('cat_moods_toggle_all'),
                            title: const Text('Estados reactivos'),
                            subtitle: Text(
                              settings.allReactiveCatMoodsEnabled
                                  ? 'Todos activos (${CatMood.reactiveMoods.length} de ${CatMood.reactiveMoods.length}) • Desactívalos juntos o uno por uno'
                                  : !settings.anyReactiveCatMoodEnabled
                                  ? 'Todos desactivados • El gato permanece en estado Feliz'
                                  : '${settings.enabledReactiveCatMoodCount} de ${CatMood.reactiveMoods.length} activos',
                            ),
                            value: settings.anyReactiveCatMoodEnabled,
                            onChanged: controller.setAllReactiveCatMoodsEnabled,
                          ),
                          const Divider(height: 1),
                          for (var i = 0; i < CatMood.values.length; i++) ...[
                            _CatMoodGuideRow(
                              mood: CatMood.values[i],
                              isEnabled: settings.isCatMoodEnabled(
                                CatMood.values[i],
                              ),
                              onChanged: CatMood.values[i].isBaseMood
                                  ? null
                                  : (enabled) => controller.setCatMoodEnabled(
                                      CatMood.values[i],
                                      enabled,
                                    ),
                              svgMarkup: registry.buildFallbackSvg(
                                appearance: settings.catAppearance,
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
    required this.onChanged,
    required this.svgMarkup,
    required this.badgeBackground,
    required this.badgeBorderColor,
  });

  final CatMood mood;
  final bool isEnabled;
  final ValueChanged<bool>? onChanged;
  final String svgMarkup;
  final Color badgeBackground;
  final Color badgeBorderColor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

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
              child: SvgPicture.string(
                svgMarkup,
                semanticsLabel: 'Estado ${mood.displayName}',
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: AnimatedOpacity(
              opacity: isEnabled ? 1 : 0.55,
              duration: const Duration(milliseconds: 180),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    mood.displayName,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    mood.shortDescription,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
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
                'Base',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSecondaryContainer,
                  fontWeight: FontWeight.w700,
                ),
              ),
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

    return InkWell(onTap: () => onChanged!(!isEnabled), child: content);
  }
}
