import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/platform/platform.dart';
import '../../../../core/responsive/responsive.dart';
import '../../../../core/theme/theme.dart';
import '../../../cat_companion/presentation/widgets/cat_avatar_widget.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../domain/entities/onboarding_step.dart';
import '../widgets/onboarding_features_preview.dart';
import '../widgets/onboarding_page_indicator.dart';
import '../widgets/onboarding_personalize_panel.dart';
import '../widgets/onboarding_welcome_hero.dart';

/// Pantalla de bienvenida (onboarding) 100 % offline y 100 % responsiva
/// para Catculadora.
///
/// - En vertical (`Compact`): layout de una columna desplazable (0 overflows
///   incluso con `TextScaler` grande).
/// - En horizontal o tablet (`useTwoPaneLayout` / `isShortHeight`): layout de
///   dos paneles (ilustración a la izquierda, texto y controles a la derecha).
/// - Cuando [isReplay] es `true` (abierta desde Ajustes), al terminar cierra
///   la ruta y regresa a Ajustes.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({this.isReplay = false, super.key});

  final bool isReplay;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  late final PageController _pageController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  OnboardingStep get _currentStep => OnboardingStep.values[_currentIndex];

  void _goToPage(int index) {
    final hapticsEnabled = ref.read(
      settingsControllerProvider.select((s) => s.hapticsEnabled),
    );
    ref
        .read(hapticServiceProvider)
        .trigger(CatHapticType.operatorKey, enabled: hapticsEnabled);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  void _finishOnboarding() {
    final settings = ref.read(settingsControllerProvider);
    ref
        .read(hapticServiceProvider)
        .trigger(CatHapticType.equalsOrClear, enabled: settings.hapticsEnabled);
    ref.read(settingsControllerProvider.notifier).completeOnboarding();
    if (widget.isReplay && mounted) {
      Navigator.of(context).maybePop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return PopScope(
      canPop: widget.isReplay || _currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _currentIndex > 0) {
          _goToPage(_currentIndex - 1);
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final metrics = WindowMetrics.fromConstraints(constraints);
              final isCompactVertical =
                  metrics.isShortHeight || constraints.maxHeight < 680;
              final useTwoColumns =
                  metrics.useTwoPaneLayout ||
                  (metrics.isShortHeight && constraints.maxWidth >= 560);

              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 920),
                  child: Column(
                    children: [
                      // Barra superior: marca + botón Omitir / Cerrar
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          16,
                          metrics.isShortHeight ? 6 : 12,
                          16,
                          4,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    l10n.appTitle,
                                    maxLines: 1,
                                    style: theme.textTheme.titleMedium
                                        ?.copyWith(
                                          fontWeight: FontWeight.w800,
                                          color: colorScheme.primary,
                                        ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (!_currentStep.isLast)
                              TextButton(
                                key: const ValueKey('onboarding_skip_button'),
                                onPressed: _finishOnboarding,
                                child: Text(
                                  widget.isReplay
                                      ? l10n.onboardingClose
                                      : l10n.onboardingSkip,
                                ),
                              )
                            else if (widget.isReplay)
                              TextButton(
                                key: const ValueKey('onboarding_close_button'),
                                onPressed: _finishOnboarding,
                                child: Text(l10n.onboardingClose),
                              ),
                          ],
                        ),
                      ),
                      // Contenido deslizable de los 3 pasos
                      Expanded(
                        child: PageView.builder(
                          key: const ValueKey('onboarding_page_view'),
                          controller: _pageController,
                          itemCount: OnboardingStep.values.length,
                          onPageChanged: (index) {
                            setState(() => _currentIndex = index);
                          },
                          itemBuilder: (context, index) {
                            final step = OnboardingStep.values[index];
                            return _OnboardingSlide(
                              step: step,
                              useTwoColumns: useTwoColumns,
                              compact: isCompactVertical,
                            );
                          },
                        ),
                      ),
                      // Barra inferior: indicadores + Atrás / Siguiente / Empezar
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          16,
                          metrics.isShortHeight ? 4 : 8,
                          16,
                          metrics.isShortHeight ? 10 : 16,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            OnboardingPageIndicator(
                              count: OnboardingStep.values.length,
                              currentIndex: _currentIndex,
                            ),
                            SizedBox(height: metrics.isShortHeight ? 8 : 14),
                            Row(
                              children: [
                                if (!_currentStep.isFirst) ...[
                                  Flexible(
                                    child: OutlinedButton.icon(
                                      key: const ValueKey(
                                        'onboarding_back_button',
                                      ),
                                      onPressed: () =>
                                          _goToPage(_currentIndex - 1),
                                      icon: const Icon(
                                        Icons.arrow_back_rounded,
                                        size: 18,
                                      ),
                                      label: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(l10n.onboardingBack),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                ],
                                Expanded(
                                  flex: 2,
                                  child: _currentStep.isLast
                                      ? FilledButton.icon(
                                          key: const ValueKey(
                                            'onboarding_finish_button',
                                          ),
                                          onPressed: _finishOnboarding,
                                          icon: const Icon(
                                            Icons.check_rounded,
                                            size: 19,
                                          ),
                                          label: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(
                                              widget.isReplay
                                                  ? l10n.onboardingDone
                                                  : l10n.onboardingStart,
                                            ),
                                          ),
                                        )
                                      : FilledButton.icon(
                                          key: const ValueKey(
                                            'onboarding_next_button',
                                          ),
                                          onPressed: () =>
                                              _goToPage(_currentIndex + 1),
                                          iconAlignment: IconAlignment.end,
                                          icon: const Icon(
                                            Icons.arrow_forward_rounded,
                                            size: 19,
                                          ),
                                          label: FittedBox(
                                            fit: BoxFit.scaleDown,
                                            child: Text(l10n.onboardingNext),
                                          ),
                                        ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _OnboardingSlide extends ConsumerWidget {
  const _OnboardingSlide({
    required this.step,
    required this.useTwoColumns,
    required this.compact,
  });

  final OnboardingStep step;
  final bool useTwoColumns;
  final bool compact;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final catTheme = context.catTheme;
    final l10n = context.l10n;
    final professionalMode = ref.watch(
      settingsControllerProvider.select((s) => s.professionalMode),
    );

    if (useTwoColumns) {
      return SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        child: Row(
          children: [
            Expanded(
              flex: 5,
              child: Center(
                child: switch (step) {
                  OnboardingStep.welcome => OnboardingWelcomeHero(
                    compact: compact,
                    showBadges: false,
                  ),
                  OnboardingStep.features => OnboardingFeaturesPreview(
                    compact: compact,
                  ),
                  OnboardingStep.personalize => Container(
                    width: compact ? 132 : 180,
                    height: compact ? 132 : 180,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: catTheme.displaySurface,
                      border: Border.all(
                        color: colorScheme.primary.withValues(alpha: 0.35),
                        width: 2,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: professionalMode
                          ? ExcludeSemantics(
                              child: Icon(
                                Icons.calculate_rounded,
                                size: compact ? 54 : 72,
                                color: colorScheme.primary,
                              ),
                            )
                          : const CatAvatarWidget(),
                    ),
                  ),
                },
              ),
            ),
            const SizedBox(width: 24),
            Expanded(
              flex: 6,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      l10n.onboardingStepTitle(step),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        fontSize: compact ? 21 : 26,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.onboardingStepSubtitle(step),
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                      fontSize: compact ? 14 : 15.5,
                    ),
                  ),
                  if (step == OnboardingStep.welcome) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        Chip(
                          avatar: Icon(
                            Icons.calculate_rounded,
                            size: 16,
                            color: colorScheme.primary,
                          ),
                          label: const Text('0.1 + 0.2 = 0.3'),
                        ),
                        Chip(
                          avatar: Icon(
                            Icons.wifi_off_rounded,
                            size: 16,
                            color: colorScheme.primary,
                          ),
                          label: Text(l10n.onboardingBadgeOffline),
                        ),
                      ],
                    ),
                  ],
                  if (step == OnboardingStep.personalize) ...[
                    const SizedBox(height: 12),
                    OnboardingPersonalizePanel(
                      showCatPreview: false,
                      compact: compact,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
    }

    final headerBlock = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          header: true,
          child: Text(
            l10n.onboardingStepTitle(step),
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              fontSize: compact ? 22 : 26,
            ),
          ),
        ),
        const SizedBox(height: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Text(
            l10n.onboardingStepSubtitle(step),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colorScheme.onSurfaceVariant,
              fontSize: compact ? 14 : 15.5,
            ),
          ),
        ),
      ],
    );

    final visualBlock = switch (step) {
      OnboardingStep.welcome => OnboardingWelcomeHero(
        compact: compact,
        showBadges: true,
      ),
      OnboardingStep.features => OnboardingFeaturesPreview(compact: compact),
      OnboardingStep.personalize => OnboardingPersonalizePanel(
        showCatPreview: true,
        compact: compact,
      ),
    };

    final titleOnTop = step == OnboardingStep.personalize;

    return LayoutBuilder(
      builder: (context, slideConstraints) {
        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (slideConstraints.maxHeight - 16).clamp(
                0,
                double.infinity,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: titleOnTop
                  ? [
                      headerBlock,
                      SizedBox(height: compact ? 12 : 18),
                      visualBlock,
                    ]
                  : [
                      visualBlock,
                      SizedBox(height: compact ? 16 : 24),
                      headerBlock,
                    ],
            ),
          ),
        );
      },
    );
  }
}
