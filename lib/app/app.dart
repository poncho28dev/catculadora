import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/platform/platform.dart';
import '../core/theme/theme.dart';
import '../features/onboarding/onboarding.dart';
import '../features/settings/presentation/providers/settings_providers.dart';
import 'app_shell.dart';

/// Raíz de la aplicación Catculadora con temas Material 3, paleta dinámica del
/// sistema (Material You en Android 12+ al seleccionar «Sistema»), Edge-to-Edge,
/// Predictive Back Gesture y flujo inicial de bienvenida (onboarding).
class CatculadorApp extends ConsumerStatefulWidget {
  const CatculadorApp({super.key, this.useGoogleFonts = false});

  final bool useGoogleFonts;

  @override
  ConsumerState<CatculadorApp> createState() => _CatculadorAppState();
}

class _CatculadorAppState extends ConsumerState<CatculadorApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(ref.read(systemDynamicPaletteProvider.notifier).refresh());
    }
  }

  @override
  Widget build(BuildContext context) {
    final settingsTheme = ref.watch(
      settingsControllerProvider.select((s) => s.themePreference),
    );
    final onboardingCompleted = ref.watch(
      settingsControllerProvider.select((s) => s.onboardingCompleted),
    );
    final dynamicPalette = ref.watch(systemDynamicPaletteProvider);
    final explicitTheme = ref.watch(themePreferenceProvider);
    final activePreference = explicitTheme != AppThemePreference.system
        ? explicitTheme
        : settingsTheme;

    final paletteForTheme = activePreference == AppThemePreference.system
        ? dynamicPalette
        : null;

    return MaterialApp(
      title: 'Catculadora',
      debugShowCheckedModeBanner: false,
      themeMode: activePreference.toThemeMode(),
      theme: AppTheme.light(
        useGoogleFonts: widget.useGoogleFonts,
        systemPalette: paletteForTheme,
      ),
      darkTheme: AppTheme.dark(
        useGoogleFonts: widget.useGoogleFonts,
        systemPalette: paletteForTheme,
      ),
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
