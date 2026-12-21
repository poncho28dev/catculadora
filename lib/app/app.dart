import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/l10n/l10n.dart';
import '../core/platform/platform.dart';
import '../core/theme/theme.dart';
import '../features/onboarding/onboarding.dart';
import '../features/pro/presentation/providers/pro_providers.dart';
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(
        ref
            .read(proPurchaseControllerProvider.notifier)
            .syncOnLifecycle(force: true),
      );
    });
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
      unawaited(
        ref.read(proPurchaseControllerProvider.notifier).syncOnLifecycle(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final activePreference = ref.watch(
      settingsControllerProvider.select((s) => s.themePreference),
    );
    final languagePreference = ref.watch(
      settingsControllerProvider.select((s) => s.languagePreference),
    );
    final onboardingCompleted = ref.watch(
      settingsControllerProvider.select((s) => s.onboardingCompleted),
    );
    final dynamicPalette = ref.watch(systemDynamicPaletteProvider);

    final paletteForTheme = activePreference == AppThemePreference.system
        ? dynamicPalette
        : null;
    final explicitLocale = languagePreference.localeCode != null
        ? Locale(languagePreference.localeCode!)
        : null;

    return MaterialApp(
      onGenerateTitle: (context) => context.l10n.appTitle,
      debugShowCheckedModeBanner: false,
      locale: explicitLocale,
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const <Locale>[
        Locale('es'),
        Locale('en'),
        Locale('pt'),
        Locale('fr'),
        Locale('ja'),
      ],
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
