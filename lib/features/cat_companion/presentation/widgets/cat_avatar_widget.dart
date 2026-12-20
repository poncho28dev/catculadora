import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/theme/cat_theme_extension.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../domain/entities/cat_mood.dart';
import '../providers/cat_companion_providers.dart';

/// Avatar interactivo de la mascota de Catculadora.
///
/// - Aislado en [RepaintBoundary] para garantizar que las animaciones jamás
///   retrasen ni bloqueen el motor matemático o el teclado.
/// - Renderizado 100 % vectorial SVG ligero con microanimaciones nativas
///   (`flutter_animate`) para los 6 pelajes y 5 estados emocionales reactivos.
class CatAvatarWidget extends ConsumerWidget {
  const CatAvatarWidget({
    super.key,
    this.compact = false,
    this.interactive = true,
    this.previewAppearance,
  });

  final bool compact;
  final bool interactive;
  final CatAppearance? previewAppearance;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mood = ref.watch(catCompanionControllerProvider);
    final savedAppearance = ref.watch(
      settingsControllerProvider.select((s) => s.catAppearance),
    );
    final appearance = previewAppearance ?? savedAppearance;
    final isPlayfulEnabled = ref.watch(
      settingsControllerProvider.select(
        (s) => s.isCatMoodEnabled(CatMood.playful),
      ),
    );
    final catTheme = context.catTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final registry = ref.watch(catAssetRegistryProvider);
    final l10n = context.l10n;

    final semanticMood = l10n.catMoodSemantic(mood);
    final semanticCat = l10n.catCoatName(appearance);

    final animatedCat = _AnimatedSvgCatView(
      key: ValueKey('${appearance.name}_${mood.name}'),
      svgMarkup: registry.buildFallbackSvg(
        appearance: appearance,
        mood: mood,
        theme: catTheme,
        accentColor: colorScheme.primary,
        errorColor: colorScheme.error,
      ),
      mood: mood,
    );

    if (!interactive) {
      return RepaintBoundary(
        child: ExcludeSemantics(
          child: Padding(
            padding: EdgeInsets.all(compact ? 2 : 6),
            child: AspectRatio(aspectRatio: 1, child: animatedCat),
          ),
        ),
      );
    }

    final shouldAnnounceMood =
        mood == CatMood.playful ||
        mood == CatMood.surprised ||
        mood == CatMood.confused;

    return RepaintBoundary(
      child: Semantics(
        button: isPlayfulEnabled,
        excludeSemantics: true,
        liveRegion: shouldAnnounceMood,
        label: '$semanticCat $semanticMood',
        hint: isPlayfulEnabled ? l10n.catAvatarPetHint : null,
        child: Tooltip(
          message: '$semanticCat • $semanticMood',
          excludeFromSemantics: true,
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: isPlayfulEnabled
                  ? () =>
                        ref.read(catCompanionControllerProvider.notifier).pet()
                  : null,
              borderRadius: BorderRadius.circular(24),
              child: Padding(
                padding: EdgeInsets.all(compact ? 2 : 6),
                child: AspectRatio(aspectRatio: 1, child: animatedCat),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedSvgCatView extends StatelessWidget {
  const _AnimatedSvgCatView({
    required this.svgMarkup,
    required this.mood,
    super.key,
  });

  final String svgMarkup;
  final CatMood mood;

  @override
  Widget build(BuildContext context) {
    final picture = SvgPicture.string(svgMarkup);

    return switch (mood) {
      CatMood.playful =>
        picture
            .animate()
            .scale(
              begin: const Offset(0.92, 0.92),
              end: const Offset(1.06, 1.06),
              duration: 180.ms,
              curve: Curves.easeOutBack,
            )
            .then()
            .scale(
              begin: const Offset(1.06, 1.06),
              end: const Offset(1, 1),
              duration: 200.ms,
              curve: Curves.easeInOut,
            ),
      CatMood.surprised =>
        picture
            .animate()
            .moveY(begin: 4, end: -4, duration: 160.ms, curve: Curves.easeOut)
            .then()
            .moveY(
              begin: -4,
              end: 0,
              duration: 180.ms,
              curve: Curves.easeInOut,
            ),
      CatMood.confused => picture.animate().shakeX(
        hz: 3,
        amount: 3,
        duration: 320.ms,
      ),
      CatMood.sleepy => picture.animate().fade(
        begin: 0.85,
        end: 1,
        duration: 400.ms,
      ),
      CatMood.happy => picture.animate().scale(
        begin: const Offset(0.96, 0.96),
        end: const Offset(1, 1),
        duration: 220.ms,
        curve: Curves.easeOut,
      ),
    };
  }
}
