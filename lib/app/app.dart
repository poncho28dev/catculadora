import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/platform/platform.dart';
import '../core/theme/theme.dart';
import '../features/onboarding/onboarding.dart';
import '../features/settings/presentation/providers/settings_providers.dart';
import 'app_shell.dart';

/// Raíz de la aplicación Catculadora con temas Material 3, Edge-to-Edge,
/// Predictive Back Gesture y flujo inicial de bienvenida (onboarding).
class CatculadorApp extends ConsumerWidget {
  const CatculadorApp({super.key, this.useGoogleFonts = false});

  final bool useGoogleFonts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settingsTheme = ref.watch(
      settingsControllerProvider.select((s) => s.themePreference),
    );
    final onboardingCompleted = ref.watch(
      settingsControllerProvider.select((s) => s.onboardingCompleted),
    );
    final explicitTheme = ref.watch(themePreferenceProvider);
    final activePreference = explicitTheme != AppThemePreference.system
        ? explicitTheme
        : settingsTheme;

    return MaterialApp(
      title: 'Catculadora',
      debugShowCheckedModeBanner: false,
      themeMode: activePreference.toThemeMode(),
      theme: AppTheme.light(useGoogleFonts: useGoogleFonts),
      darkTheme: AppTheme.dark(useGoogleFonts: useGoogleFonts),
      builder: (context, child) {
        final brightness = Theme.of(context).brightness;
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiConfig.overlayStyleFor(brightness),
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        child: onboardingCompleted
            ? const AppShell(key: ValueKey('app_shell'))
            : const OnboardingScreen(key: ValueKey('onboarding_screen')),
      ),
    );
  }
}
