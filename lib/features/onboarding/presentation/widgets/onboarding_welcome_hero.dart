import 'package:flutter/material.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/theme.dart';
import '../../../cat_companion/presentation/widgets/cat_avatar_widget.dart';
import '../../../cat_companion/presentation/widgets/kawaii_paw_mark.dart';

/// Hero interactivo del Paso 1: mascota acariciable con insignia kawaii
/// y cápsulas de beneficios clave (precisión decimal, offline, gratis).
class OnboardingWelcomeHero extends StatelessWidget {
  const OnboardingWelcomeHero({
    required this.compact,
    required this.showBadges,
    super.key,
  });

  final bool compact;
  final bool showBadges;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final catTheme = context.catTheme;
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final circleSize = compact ? 136.0 : 188.0;
    final avatarSize = compact ? 104.0 : 144.0;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            Container(
              width: circleSize,
              height: circleSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: catTheme.displaySurface,
                border: Border.all(
                  color: colorScheme.primary.withValues(alpha: 0.35),
                  width: 2,
                ),
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    top: 14,
                    right: 20,
                    child: KawaiiPawMark(
                      size: compact ? 18 : 24,
                      color: colorScheme.primary.withValues(alpha: 0.2),
                      angle: 0.25,
                    ),
                  ),
                  Positioned(
                    bottom: 16,
                    left: 20,
                    child: KawaiiPawMark(
                      size: compact ? 16 : 20,
                      color: colorScheme.primary.withValues(alpha: 0.16),
                      angle: -0.3,
                    ),
                  ),
                  SizedBox(
                    width: avatarSize,
                    height: avatarSize,
                    child: const CatAvatarWidget(),
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: compact ? 8 : 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: colorScheme.primary.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.touch_app_rounded,
                size: 15,
                color: colorScheme.primary,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  l10n.onboardingPetHint,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colorScheme.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showBadges) ...[
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: <Widget>[
              const _FeatureBadge(
                icon: Icons.calculate_rounded,
                label: '0.1 + 0.2 = 0.3',
                isNumeric: true,
              ),
              _FeatureBadge(
                icon: Icons.wifi_off_rounded,
                label: l10n.onboardingBadgeOffline,
              ),
              _FeatureBadge(
                icon: Icons.favorite_rounded,
                label: l10n.onboardingBadgeFree,
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _FeatureBadge extends StatelessWidget {
  const _FeatureBadge({
    required this.icon,
    required this.label,
    this.isNumeric = false,
  });

  final IconData icon;
  final String label;
  final bool isNumeric;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outline.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: colorScheme.primary),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: isNumeric
                  ? AppTypography.numericStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onSurface,
                      useGoogleFonts: false,
                    )
                  : theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
