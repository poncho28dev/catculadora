import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/platform/platform.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../domain/entities/feature_tour_step.dart';
import 'feature_tour_components.dart';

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

          final card = TourTooltipCard(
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
                                painter: SpotlightScrimPainter(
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
