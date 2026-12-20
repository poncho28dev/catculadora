import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../onboarding/onboarding.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../domain/entities/calculator_mode.dart';
import '../providers/calculator_controller.dart';
import '../widgets/basic_keypad.dart';
import '../widgets/calculator_display_panel.dart';
import '../widgets/calculator_header.dart';
import '../widgets/memory_bar.dart';
import '../widgets/quick_history_panel.dart';
import '../widgets/scientific_keypad.dart';

enum _TwoPaneLeftTab { scientific, history }

/// Pantalla principal de la calculadora 100 % responsive (basada únicamente en
/// [LayoutBuilder] y [WindowMetrics], sin tamaños fijos ni `OrientationBuilder`).
class CalculatorScreen extends ConsumerStatefulWidget {
  const CalculatorScreen({
    this.onOpenHistory,
    this.onOpenSettings,
    this.showTopNavigation = true,
    super.key,
  });

  final VoidCallback? onOpenHistory;
  final VoidCallback? onOpenSettings;
  final bool showTopNavigation;

  @override
  ConsumerState<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends ConsumerState<CalculatorScreen> {
  _TwoPaneLeftTab _leftTab = _TwoPaneLeftTab.scientific;

  final GlobalKey _catTourKey = GlobalKey();
  final GlobalKey _modeTourKey = GlobalKey();
  final GlobalKey _displayTourKey = GlobalKey();
  final GlobalKey _memoryTourKey = GlobalKey();
  final GlobalKey _actionsTourKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final mode = ref.watch(
      calculatorControllerProvider.select((state) => state.mode),
    );
    final professionalMode = ref.watch(
      settingsControllerProvider.select((s) => s.professionalMode),
    );
    final featureTourCompleted = ref.watch(
      settingsControllerProvider.select((s) => s.featureTourCompleted),
    );

    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            LayoutBuilder(
              builder: (context, constraints) {
                final metrics = WindowMetrics.fromConstraints(constraints);
                final spacing = metrics.keySpacing;

                if (metrics.useTwoPaneLayout) {
                  return _buildTwoPaneLayout(
                    metrics: metrics,
                    spacing: spacing,
                  );
                }

                return _buildSinglePaneLayout(
                  mode: mode,
                  professionalMode: professionalMode,
                  spacing: spacing,
                );
              },
            ),
            if (!featureTourCompleted)
              Positioned.fill(
                child: CalculatorFeatureTourOverlay(
                  targetKeys: <FeatureTourTarget, GlobalKey>{
                    FeatureTourTarget.catCompanion: _catTourKey,
                    FeatureTourTarget.modeToggle: _modeTourKey,
                    FeatureTourTarget.displayPanel: _displayTourKey,
                    FeatureTourTarget.memoryBar: _memoryTourKey,
                    FeatureTourTarget.headerActions: _actionsTourKey,
                  },
                  onCompleted: () => ref
                      .read(settingsControllerProvider.notifier)
                      .completeFeatureTour(),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Distribución vertical (`Compact` y `!isShortHeight`):
  /// mascota en cabecera compacta, display expansible y teclado proporcional.
  Widget _buildSinglePaneLayout({
    required CalculatorMode mode,
    required bool professionalMode,
    required double spacing,
  }) {
    final isScientific = mode == CalculatorMode.scientific;

    return Padding(
      padding: EdgeInsets.fromLTRB(spacing, 6, spacing, spacing),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: professionalMode ? 8 : (isScientific ? 10 : 14),
            child: CalculatorHeader(
              catAnchorKey: _catTourKey,
              actionsAnchorKey: _actionsTourKey,
              onOpenHistory: widget.showTopNavigation
                  ? widget.onOpenHistory
                  : null,
              onOpenSettings: widget.showTopNavigation
                  ? widget.onOpenSettings
                  : null,
            ),
          ),
          SizedBox(height: spacing * 0.6),
          Expanded(
            flex: isScientific ? 18 : (professionalMode ? 28 : 24),
            child: CalculatorDisplayPanel(
              key: _displayTourKey,
              showModeToggle: true,
              modeToggleAnchorKey: _modeTourKey,
            ),
          ),
          SizedBox(height: spacing * 0.8),
          Expanded(
            flex: isScientific ? 9 : 8,
            child: MemoryBar(key: _memoryTourKey, spacing: spacing),
          ),
          SizedBox(height: spacing * 0.8),
          if (isScientific) ...[
            Expanded(flex: 24, child: ScientificKeypad(spacing: spacing)),
            SizedBox(height: spacing * 0.8),
          ],
          Expanded(
            flex: isScientific ? 39 : 54,
            child: BasicKeypad(spacing: spacing),
          ),
        ],
      ),
    );
  }

  /// Distribución de dos paneles (`Medium`, `Expanded` o `isShortHeight`):
  /// izquierda: mascota + display + panel científico/historial;
  /// derecha: barra de memoria + teclado numérico principal.
  Widget _buildTwoPaneLayout({
    required WindowMetrics metrics,
    required double spacing,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Padding(
      padding: EdgeInsets.all(spacing),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            flex: 46,
            child: FocusTraversalGroup(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    flex: metrics.isShortHeight ? 21 : 16,
                    child: CalculatorHeader(
                      catAnchorKey: _catTourKey,
                      actionsAnchorKey: _actionsTourKey,
                      onOpenHistory: widget.showTopNavigation
                          ? widget.onOpenHistory
                          : null,
                      onOpenSettings: widget.showTopNavigation
                          ? widget.onOpenSettings
                          : null,
                      trailingAction: Padding(
                        key: _modeTourKey,
                        padding: const EdgeInsets.only(right: 2),
                        child: ActionChip(
                          key: const ValueKey('two_pane_tab_toggle'),
                          materialTapTargetSize: MaterialTapTargetSize.padded,
                          backgroundColor: colorScheme.surfaceContainer,
                          label: Text(
                            _leftTab == _TwoPaneLeftTab.scientific
                                ? context.l10n.navHistory
                                : context.l10n.modeScientific,
                            style: theme.textTheme.labelMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: colorScheme.onSurface,
                            ),
                          ),
                          onPressed: () {
                            setState(() {
                              _leftTab = _leftTab == _TwoPaneLeftTab.scientific
                                  ? _TwoPaneLeftTab.history
                                  : _TwoPaneLeftTab.scientific;
                            });
                          },
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: spacing * 0.6),
                  Expanded(
                    flex: metrics.isShortHeight ? 35 : 36,
                    child: CalculatorDisplayPanel(
                      key: _displayTourKey,
                      compact: metrics.isShortHeight,
                    ),
                  ),
                  SizedBox(height: spacing * 0.8),
                  Expanded(
                    flex: metrics.isShortHeight ? 44 : 48,
                    child: _leftTab == _TwoPaneLeftTab.scientific
                        ? ScientificKeypad(spacing: spacing * 0.85)
                        : const QuickHistoryPanel(),
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: spacing * 1.2),
          Expanded(
            flex: 54,
            child: FocusTraversalGroup(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 13,
                        child: MemoryBar(key: _memoryTourKey, spacing: spacing),
                      ),
                      SizedBox(height: spacing * 0.8),
                      Expanded(flex: 87, child: BasicKeypad(spacing: spacing)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
