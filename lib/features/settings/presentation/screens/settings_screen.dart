import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/math_engine/models/angle_unit.dart';
import '../../../../core/platform/platform.dart';
import '../../../../core/theme/theme.dart';
import '../../../cat_companion/presentation/widgets/cat_avatar_widget.dart';
import '../../../onboarding/onboarding.dart';
import '../providers/settings_providers.dart';
import 'appearance_settings_screen.dart';
import 'audio_haptics_settings_screen.dart';
import 'calculation_settings_screen.dart';
import 'cat_companion_settings_screen.dart';

/// Menú principal limpio de Ajustes de Catculadora.
///
/// Cada grupo de configuración abre su propia pantalla dedicada con soporte
/// nativo para **Predictive Back Gesture**, manteniendo la vista principal
/// clara y sin saturación.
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
          const SnackBar(
            content: Text(
              'No se pudo abrir el navegador. Enlace copiado al portapapeles.',
            ),
            behavior: SnackBarBehavior.floating,
            duration: Duration(milliseconds: 1800),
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

    final catSubtitle = settings.professionalMode
        ? 'Oculta • Modo Profesional activo'
        : settings.catAppearance.semanticName;

    final themeLabel = switch (settings.themePreference) {
      AppThemePreference.system => 'Sistema',
      AppThemePreference.light => 'Claro',
      AppThemePreference.dark => 'Oscuro',
    };
    final appearanceParts = <String>[
      'Tema $themeLabel',
      if (settings.keepScreenOn) 'Pantalla encendida',
      if (!settings.allowRotation) 'Solo vertical',
    ];
    final appearanceSubtitle = appearanceParts.join(' • ');

    final audioSubtitle =
        '${settings.hapticsEnabled ? 'Vibración activa' : 'Sin vibración'} • '
        '${settings.soundEnabled ? 'Sonidos activos' : 'Sin sonido'}';

    final angleLabel = settings.defaultAngleUnit == AngleUnit.degrees
        ? 'DEG'
        : 'RAD';
    final calcSubtitle = '$angleLabel • ${settings.numberGroupingStyle.label}';

    return PopScope(
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: showBackButton,
          title: const Text('Ajustes'),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text('Configuración', style: theme.textTheme.titleMedium),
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
                                  child: CatAvatarWidget(compact: true),
                                ),
                          title: 'Mascota y Color',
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
                          title: 'Apariencia y Pantalla',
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
                          title: 'Sonido y Vibración',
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
                          title: 'Cálculo y Formato',
                          subtitle: calcSubtitle,
                          onTap: () =>
                              _open(context, const CalculationSettingsScreen()),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Guías y Privacidad',
                    style: theme.textTheme.titleMedium,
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
                          title: 'Ver guía de bienvenida',
                          subtitle:
                              'Repasa el recorrido inicial de Catculadora',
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
                          title: 'Ver recorrido de funciones',
                          subtitle:
                              'Muestra de nuevo las funciones sobre la calculadora',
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
                          title: 'Guía interactiva de memoria',
                          subtitle:
                              'Aprende practicando cómo usar MC, MR, M+ y M−',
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
                          title: 'Política de privacidad',
                          subtitle: 'Se abre en el navegador externo',
                          trailingIcon: Icons.open_in_new_rounded,
                          onTap: () => _openPrivacyPolicy(context, ref),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Card(
                    child: ListTile(
                      leading: Icon(
                        Icons.verified_user_outlined,
                        color: colorScheme.primary,
                      ),
                      title: const Text('Catculadora • 100 % Gratis y Offline'),
                      subtitle: const Text(
                        'Sin anuncios, sin compras integradas y sin conexión a internet.',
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
      trailing: Icon(trailingIcon),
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
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, size: 22, color: color),
    );
  }
}
