import 'package:flutter/material.dart';

import '../core/l10n/l10n.dart';
import '../core/responsive/responsive.dart';
import '../features/calculator/presentation/screens/calculator_screen.dart';
import '../features/history/presentation/screens/history_screen.dart';
import '../features/settings/presentation/screens/settings_screen.dart';

enum AppDestination { calculator, history, settings }

/// Shell de navegación 100 % adaptativo:
/// - En `Expanded` (`> 840 dp`): muestra [NavigationRail] lateral sin robar
///   altura vertical al teclado.
/// - En `Compact` y `Medium`: muestra [CalculatorScreen] como raíz y abre
///   Historial y Ajustes vía rutas con soporte nativo para
///   **Predictive Back Gesture**.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  AppDestination _selected = AppDestination.calculator;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final metrics = WindowMetrics.fromConstraints(constraints);
        final useRail = metrics.sizeClass == WindowSizeClass.expanded;

        if (!useRail) {
          return CalculatorScreen(
            onOpenHistory: () => _pushRoute(context, const HistoryScreen()),
            onOpenSettings: () => _pushRoute(context, const SettingsScreen()),
          );
        }

        final colorScheme = Theme.of(context).colorScheme;
        final l10n = context.l10n;
        return Scaffold(
          body: SafeArea(
            child: Row(
              children: [
                NavigationRail(
                  key: const ValueKey('expanded_navigation_rail'),
                  selectedIndex: _selected.index,
                  backgroundColor: colorScheme.surface,
                  labelType: NavigationRailLabelType.all,
                  onDestinationSelected: (index) {
                    setState(() {
                      _selected = AppDestination.values[index];
                    });
                  },
                  destinations: <NavigationRailDestination>[
                    NavigationRailDestination(
                      icon: const Icon(Icons.calculate_outlined),
                      selectedIcon: const Icon(Icons.calculate_rounded),
                      label: Text(l10n.navCalculator),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.history_outlined),
                      selectedIcon: const Icon(Icons.history_rounded),
                      label: Text(l10n.navHistory),
                    ),
                    NavigationRailDestination(
                      icon: const Icon(Icons.settings_outlined),
                      selectedIcon: const Icon(Icons.settings_rounded),
                      label: Text(l10n.navSettings),
                    ),
                  ],
                ),
                VerticalDivider(
                  width: 1,
                  color: colorScheme.outline.withValues(alpha: 0.3),
                ),
                Expanded(
                  child: switch (_selected) {
                    AppDestination.calculator => const CalculatorScreen(
                      showTopNavigation: false,
                    ),
                    AppDestination.history => HistoryScreen(
                      showBackButton: false,
                      onEntryReused: () =>
                          setState(() => _selected = AppDestination.calculator),
                    ),
                    AppDestination.settings => SettingsScreen(
                      showBackButton: false,
                      onReplayTour: () =>
                          setState(() => _selected = AppDestination.calculator),
                    ),
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _pushRoute(BuildContext context, Widget page) {
    Navigator.of(
      context,
    ).push<void>(MaterialPageRoute<void>(builder: (_) => page));
  }
}
