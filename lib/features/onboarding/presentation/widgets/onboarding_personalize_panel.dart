import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/platform/platform.dart';
import '../../../../core/theme/theme.dart';
import '../../../cat_companion/data/cat_asset_registry.dart';
import '../../../cat_companion/presentation/widgets/cat_avatar_widget.dart';
import '../../../settings/presentation/providers/settings_providers.dart';

/// Panel interactivo del Paso 3 que permite elegir en vivo el color de gato,
/// el tema visual y los sonidos de teclas antes de entrar a la calculadora.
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
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final catTheme = context.catTheme;

    return Container(
      constraints: const BoxConstraints(maxWidth: 440),
      padding: EdgeInsets.all(compact ? 12 : 16),
      decoration: BoxDecoration(
        color: catTheme.displaySurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colorScheme.outline.withValues(alpha: 0.45)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showCatPreview) ...[
            Center(
              child: SizedBox(
                width: compact ? 76 : 92,
                height: compact ? 76 : 92,
                child: const CatAvatarWidget(),
              ),
            ),
            SizedBox(height: compact ? 8 : 10),
          ],
          Text(
            'Elige tu gato',
            style: theme.textTheme.labelLarge?.copyWith(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: CatAppearance.values
                .map((coat) {
                  final palette = CatAssetRegistry.paletteFor(coat);
                  final isSelected = settings.catAppearance == coat;
                  return ChoiceChip(
                    key: ValueKey('onboarding_cat_${coat.name}'),
                    selected: isSelected,
                    visualDensity: VisualDensity.compact,
                    avatar: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: palette.swatchColor,
                        shape: BoxShape.circle,
                        border: Border.all(color: colorScheme.outline),
                      ),
                    ),
                    label: Text(coat.shortLabel),
                    onSelected: (_) {
                      haptics.trigger(
                        CatHapticType.digit,
                        enabled: settings.hapticsEnabled,
                      );
                      controller.setCatAppearance(coat);
                    },
                  );
                })
                .toList(growable: false),
          ),
          SizedBox(height: compact ? 10 : 14),
          Text(
            'Tema de la aplicación',
            style: theme.textTheme.labelLarge?.copyWith(
              color: colorScheme.onSurface,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          SegmentedButton<AppThemePreference>(
            key: const ValueKey('onboarding_theme_segmented'),
            showSelectedIcon: false,
            segments: const <ButtonSegment<AppThemePreference>>[
              ButtonSegment(
                value: AppThemePreference.system,
                label: FittedBox(fit: BoxFit.scaleDown, child: Text('Sistema')),
                icon: Icon(Icons.brightness_auto_rounded, size: 18),
              ),
              ButtonSegment(
                value: AppThemePreference.light,
                label: FittedBox(fit: BoxFit.scaleDown, child: Text('Claro')),
                icon: Icon(Icons.light_mode_rounded, size: 18),
              ),
              ButtonSegment(
                value: AppThemePreference.dark,
                label: FittedBox(fit: BoxFit.scaleDown, child: Text('Oscuro')),
                icon: Icon(Icons.dark_mode_rounded, size: 18),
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
              'Sonidos de teclas',
              style: theme.textTheme.bodyLarge?.copyWith(
                fontSize: 14.5,
                fontWeight: FontWeight.w600,
              ),
            ),
            subtitle: Text(
              'Tonos suaves 100 % offline al pulsar',
              style: theme.textTheme.bodyMedium?.copyWith(fontSize: 12),
            ),
            value: settings.soundEnabled,
            onChanged: (value) {
              haptics.trigger(
                CatHapticType.digit,
                enabled: settings.hapticsEnabled,
              );
              controller.setSoundEnabled(value);
            },
          ),
        ],
      ),
    );
  }
}
