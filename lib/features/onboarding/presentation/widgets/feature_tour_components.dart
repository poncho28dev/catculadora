import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../domain/entities/feature_tour_step.dart';
import '../screens/memory_guide_screen.dart';

/// Tarjeta informativa accesible del recorrido interactivo de funciones.
class TourTooltipCard extends StatelessWidget {
  const TourTooltipCard({
    required this.target,
    required this.stepIndex,
    required this.totalSteps,
    required this.onBack,
    required this.onNext,
    required this.onSkip,
    super.key,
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

/// Pintor del scrim oscuro con recorte redondeado (*spotlight*) sobre el objetivo.
class SpotlightScrimPainter extends CustomPainter {
  const SpotlightScrimPainter({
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
  bool shouldRepaint(covariant SpotlightScrimPainter oldDelegate) {
    return oldDelegate.holeRect != holeRect ||
        oldDelegate.ringColor != ringColor;
  }
}
