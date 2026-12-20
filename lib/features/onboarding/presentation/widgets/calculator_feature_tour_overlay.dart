import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/platform/platform.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../domain/entities/feature_tour_step.dart';
import '../screens/memory_guide_screen.dart';

/// Overlay interactivo (*spotlight / coach marks*) que resalta y explica las
/// funciones principales directamente sobre la pantalla de la calculadora la
/// primera vez que entra el usuario.
class CalculatorFeatureTourOverlay extends ConsumerStatefulWidget {
  const CalculatorFeatureTourOverlay({
    required this.targetKeys,
    required this.onCompleted,
    super.key,
  });

  final Map<FeatureTourTarget, GlobalKey> targetKeys;
  final VoidCallback onCompleted;

  @override
  ConsumerState<CalculatorFeatureTourOverlay> createState() =>
      _CalculatorFeatureTourOverlayState();
}

class _CalculatorFeatureTourOverlayState
    extends ConsumerState<CalculatorFeatureTourOverlay> {
  final GlobalKey _overlayKey = GlobalKey();
  List<FeatureTourTarget> _activeSteps = const <FeatureTourTarget>[];
  Map<FeatureTourTarget, Rect> _measuredRects =
      const <FeatureTourTarget, Rect>{};
  int _stepIndex = 0;
  Size? _lastViewportSize;

  @override
  void initState() {
    super.initState();
    _scheduleMeasurement();
  }

  @override
  void didUpdateWidget(covariant CalculatorFeatureTourOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    _scheduleMeasurement();
  }

  void _scheduleMeasurement() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _measureTargets();
    });
  }

  void _measureTargets() {
    final overlayContext = _overlayKey.currentContext;
    final overlayBox = overlayContext?.findRenderObject() as RenderBox?;
    if (overlayBox == null || !overlayBox.hasSize) return;

    final overlaySize = overlayBox.size;
    final nextRects = <FeatureTourTarget, Rect>{};
    final nextSteps = <FeatureTourTarget>[];

    for (final target in FeatureTourTarget.values) {
      final key = widget.targetKeys[target];
      final targetContext = key?.currentContext;
      final targetBox = targetContext?.findRenderObject() as RenderBox?;
      if (targetBox == null || !targetBox.hasSize || !targetBox.attached) {
        continue;
      }

      final topLeft = targetBox.localToGlobal(
        Offset.zero,
        ancestor: overlayBox,
      );
      final rawRect = topLeft & targetBox.size;
      if (rawRect.width <= 1 || rawRect.height <= 1) {
        continue;
      }

      const pad = 6.0;
      final padded = Rect.fromLTRB(
        (rawRect.left - pad).clamp(2.0, overlaySize.width - 2.0),
        (rawRect.top - pad).clamp(2.0, overlaySize.height - 2.0),
        (rawRect.right + pad).clamp(2.0, overlaySize.width - 2.0),
        (rawRect.bottom + pad).clamp(2.0, overlaySize.height - 2.0),
      );
      nextRects[target] = padded;
      nextSteps.add(target);
    }

    if (nextSteps.isEmpty) return;

    final clampedIndex = _stepIndex.clamp(0, nextSteps.length - 1);
    final changed =
        nextSteps.length != _activeSteps.length ||
        clampedIndex != _stepIndex ||
        !_rectsEqual(_measuredRects, nextRects);

    if (changed) {
      setState(() {
        _activeSteps = nextSteps;
        _measuredRects = nextRects;
        _stepIndex = clampedIndex;
      });
    }
  }

  bool _rectsEqual(
    Map<FeatureTourTarget, Rect> a,
    Map<FeatureTourTarget, Rect> b,
  ) {
    if (a.length != b.length) return false;
    for (final entry in a.entries) {
      final other = b[entry.key];
      if (other == null) return false;
      if ((other.left - entry.value.left).abs() > 0.5 ||
          (other.top - entry.value.top).abs() > 0.5 ||
          (other.right - entry.value.right).abs() > 0.5 ||
          (other.bottom - entry.value.bottom).abs() > 0.5) {
        return false;
      }
    }
    return true;
  }

  void _triggerHaptic(CatHapticType type) {
    final enabled = ref.read(
      settingsControllerProvider.select((s) => s.hapticsEnabled),
    );
    ref.read(hapticServiceProvider).trigger(type, enabled: enabled);
  }

  void _goNext() {
    if (_stepIndex >= _activeSteps.length - 1) {
      _finish();
      return;
    }
    _triggerHaptic(CatHapticType.operatorKey);
    setState(() => _stepIndex += 1);
  }

  void _goBack() {
    if (_stepIndex <= 0) return;
    _triggerHaptic(CatHapticType.digit);
    setState(() => _stepIndex -= 1);
  }

  void _finish() {
    _triggerHaptic(CatHapticType.equalsOrClear);
    widget.onCompleted();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_stepIndex > 0) {
          _goBack();
        } else {
          _finish();
        }
      },
      child: LayoutBuilder(
        key: _overlayKey,
        builder: (context, constraints) {
          final viewport = constraints.biggest;
          if (_lastViewportSize != viewport) {
            _lastViewportSize = viewport;
            _scheduleMeasurement();
          }

          if (_activeSteps.isEmpty) {
            return const SizedBox.shrink();
          }

          final currentTarget = _activeSteps[_stepIndex];
          final targetRect = _measuredRects[currentTarget];
          if (targetRect == null) {
            return const SizedBox.shrink();
          }

          final card = _TourTooltipCard(
            target: currentTarget,
            stepIndex: _stepIndex,
            totalSteps: _activeSteps.length,
            onBack: _stepIndex > 0 ? _goBack : null,
            onNext: _goNext,
            onSkip: _finish,
          );

          return BlockSemantics(
            child: FocusScope(
              autofocus: true,
              child: Semantics(
                scopesRoute: true,
                namesRoute: true,
                explicitChildNodes: true,
                label: context.l10n.tourQuickGuideProgress(
                  _stepIndex + 1,
                  _activeSteps.length,
                ),
                child: Stack(
                  children: [
                    // Capa oscura con recorte spotlight animado que bloquea toques accidentales.
                    Positioned.fill(
                      child: ExcludeSemantics(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: _goNext,
                          child: TweenAnimationBuilder<Rect?>(
                            tween: RectTween(end: targetRect),
                            duration: const Duration(milliseconds: 240),
                            curve: Curves.easeOutCubic,
                            builder: (context, animatedRect, _) {
                              return CustomPaint(
                                painter: _SpotlightScrimPainter(
                                  holeRect: animatedRect ?? targetRect,
                                  ringColor: colorScheme.primary,
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                    _positionTooltip(
                      viewport: viewport,
                      targetRect: targetRect,
                      child: card,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _positionTooltip({
    required Size viewport,
    required Rect targetRect,
    required Widget child,
  }) {
    const margin = 14.0;
    const gap = 12.0;
    final maxCardWidth = math.min(400.0, viewport.width - margin * 2);

    final spaceBelow = viewport.height - targetRect.bottom - margin - gap;
    final spaceAbove = targetRect.top - margin - gap;
    final spaceRight = viewport.width - targetRect.right - margin - gap;
    final spaceLeft = targetRect.left - margin - gap;

    // 1. Preferencia vertical (abajo o arriba si hay altura cómoda).
    if (spaceBelow >= 165 && spaceBelow >= spaceAbove) {
      return Positioned(
        left: margin,
        right: margin,
        top: targetRect.bottom + gap,
        bottom: margin,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: maxCardWidth,
              maxHeight: spaceBelow,
            ),
            child: child,
          ),
        ),
      );
    }

    if (spaceAbove >= 165) {
      return Positioned(
        left: margin,
        right: margin,
        top: margin,
        bottom: viewport.height - targetRect.top + gap,
        child: Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: maxCardWidth,
              maxHeight: spaceAbove,
            ),
            child: child,
          ),
        ),
      );
    }

    // 2. En pantallas horizontales bajas (ej. 800x360), colocar a derecha o izquierda.
    if (spaceRight >= 230 && spaceRight >= spaceLeft) {
      return Positioned(
        left: targetRect.right + gap,
        right: margin,
        top: margin,
        bottom: margin,
        child: Align(
          alignment: Alignment.centerLeft,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: math.min(maxCardWidth, spaceRight),
              maxHeight: viewport.height - margin * 2,
            ),
            child: child,
          ),
        ),
      );
    }

    if (spaceLeft >= 230) {
      return Positioned(
        left: margin,
        right: viewport.width - targetRect.left + gap,
        top: margin,
        bottom: margin,
        child: Align(
          alignment: Alignment.centerRight,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: math.min(maxCardWidth, spaceLeft),
              maxHeight: viewport.height - margin * 2,
            ),
            child: child,
          ),
        ),
      );
    }

    // 3. Fallback seguro centrado con scroll interno si el espacio es extremo.
    return Positioned.fill(
      child: Padding(
        padding: const EdgeInsets.all(margin),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: maxCardWidth,
              maxHeight: viewport.height - margin * 2,
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}

class _TourTooltipCard extends StatelessWidget {
  const _TourTooltipCard({
    required this.target,
    required this.stepIndex,
    required this.totalSteps,
    required this.onBack,
    required this.onNext,
    required this.onSkip,
  });

  final FeatureTourTarget target;
  final int stepIndex;
  final int totalSteps;
  final VoidCallback? onBack;
  final VoidCallback onNext;
  final VoidCallback onSkip;

  IconData get _icon => switch (target) {
    FeatureTourTarget.catCompanion => Icons.pets_rounded,
    FeatureTourTarget.modeToggle => Icons.functions_rounded,
    FeatureTourTarget.displayPanel => Icons.calculate_rounded,
    FeatureTourTarget.memoryBar => Icons.memory_rounded,
    FeatureTourTarget.headerActions => Icons.tune_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final l10n = context.l10n;
    final isLast = stepIndex == totalSteps - 1;

    return Material(
      key: const ValueKey('feature_tour_card'),
      elevation: 8,
      color: colorScheme.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(
          color: colorScheme.primary.withValues(alpha: 0.65),
          width: 1.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ExcludeSemantics(
                  child: Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(_icon, size: 17, color: colorScheme.primary),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.tourQuickGuideProgress(stepIndex + 1, totalSteps),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                TextButton(
                  key: const ValueKey('tour_skip_button'),
                  style: TextButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                  onPressed: onSkip,
                  child: Text(l10n.onboardingSkip),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Semantics(
                      header: true,
                      liveRegion: true,
                      child: Text(
                        l10n.tourTargetTitle(target),
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.tourTargetDescription(target),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (target == FeatureTourTarget.memoryBar) ...[
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: FilledButton.tonalIcon(
                          key: const ValueKey('tour_open_memory_guide_button'),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(48, 48),
                          ),
                          onPressed: () {
                            Navigator.of(context).push<void>(
                              MaterialPageRoute<void>(
                                builder: (_) => const MemoryGuideScreen(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.play_arrow_rounded, size: 17),
                          label: Text(l10n.tourTryMemoryGuide),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                if (onBack != null) ...[
                  Flexible(
                    child: OutlinedButton(
                      key: const ValueKey('tour_back_button'),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      onPressed: onBack,
                      child: Text(
                        l10n.onboardingBack,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                ],
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    key: ValueKey(
                      isLast ? 'tour_finish_button' : 'tour_next_button',
                    ),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    onPressed: onNext,
                    child: Text(
                      isLast ? l10n.tourGotIt : l10n.onboardingNext,
                      maxLines: 2,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SpotlightScrimPainter extends CustomPainter {
  const _SpotlightScrimPainter({
    required this.holeRect,
    required this.ringColor,
  });

  final Rect holeRect;
  final Color ringColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(holeRect, const Radius.circular(18));

    final scrimPath = Path()
      ..fillType = PathFillType.evenOdd
      ..addRect(Offset.zero & size)
      ..addRRect(rrect);

    canvas.drawPath(
      scrimPath,
      Paint()..color = Colors.black.withValues(alpha: 0.68),
    );

    canvas.drawRRect(
      rrect,
      Paint()
        ..color = ringColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  @override
  bool shouldRepaint(covariant _SpotlightScrimPainter oldDelegate) {
    return oldDelegate.holeRect != holeRect ||
        oldDelegate.ringColor != ringColor;
  }
}
