import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/l10n.dart';
import '../../../../core/platform/platform.dart';
import '../../../../core/theme/theme.dart';
import '../../../settings/presentation/providers/settings_providers.dart';
import '../../domain/entities/memory_guide_step.dart';

/// Guía interactiva 100 % offline para aprender practicando cómo funcionan
/// las teclas de memoria (`MC`, `MR`, `M+`, `M−`) sin alterar la memoria real
/// de la calculadora.
class MemoryGuideScreen extends ConsumerStatefulWidget {
  const MemoryGuideScreen({super.key});

  @override
  ConsumerState<MemoryGuideScreen> createState() => _MemoryGuideScreenState();
}

class _MemoryGuideScreenState extends ConsumerState<MemoryGuideScreen> {
  static const List<MemoryGuideStep> _steps = MemoryGuideStep.defaultSteps;

  int _stepIndex = 0;
  bool _stepCompleted = false;
  bool _allCompleted = false;
  bool _freePractice = false;

  late int _screenValue;
  late int _memoryValue;
  String? _feedbackMessage;
  bool _feedbackIsHint = false;

  @override
  void initState() {
    super.initState();
    _loadStep(0);
  }

  MemoryGuideStep get _currentStep => _steps[_stepIndex];

  void _loadStep(int index) {
    final step = _steps[index];
    _stepIndex = index;
    _stepCompleted = false;
    _allCompleted = false;
    _freePractice = false;
    _screenValue = step.screenValue;
    _memoryValue = step.memoryBefore;
    _feedbackMessage = null;
    _feedbackIsHint = false;
  }

  void _enterFreePractice() {
    final l10n = context.l10n;
    setState(() {
      _freePractice = true;
      _allCompleted = false;
      _stepCompleted = false;
      _screenValue = 50;
      _memoryValue = 0;
      _feedbackMessage = l10n.memoryGuideFreeIntro;
      _feedbackIsHint = false;
    });
  }

  void _triggerFeedback({required bool positive}) {
    final settings = ref.read(settingsControllerProvider);
    unawaited(
      ref
          .read(hapticServiceProvider)
          .trigger(
            positive ? CatHapticType.equalsOrClear : CatHapticType.digit,
            enabled: settings.hapticsEnabled,
          ),
    );
    unawaited(
      ref
          .read(soundServiceProvider)
          .play(
            positive
                ? CatSoundEffect.equalsChime
                : CatSoundEffect.forKeyStyle(settings.effectiveKeySoundStyle),
            enabled: settings.soundEnabled,
          ),
    );
  }

  void _onMemoryKeyTapped(MemoryKeyAction action) {
    if (_freePractice) {
      _handleFreePracticeTap(action);
      return;
    }

    if (_allCompleted) {
      return;
    }

    if (_stepCompleted) {
      _goToNextStep();
      return;
    }

    final step = _currentStep;
    final l10n = context.l10n;
    if (action != step.requiredAction) {
      _triggerFeedback(positive: false);
      setState(() {
        _feedbackIsHint = true;
        _feedbackMessage = l10n.memoryGuideWrongKeyHint(
          action.label,
          l10n.memoryActionShortTitle(action),
          step.requiredAction.label,
        );
      });
      return;
    }

    _triggerFeedback(positive: true);
    setState(() {
      _memoryValue = step.memoryAfter;
      _screenValue = step.screenAfter;
      _stepCompleted = true;
      _feedbackIsHint = false;
      _feedbackMessage = l10n.memoryGuideStepFeedback(_stepIndex);
    });
  }

  void _handleFreePracticeTap(MemoryKeyAction action) {
    final l10n = context.l10n;
    _triggerFeedback(positive: action == MemoryKeyAction.memoryRecall);
    setState(() {
      _feedbackIsHint = false;
      switch (action) {
        case MemoryKeyAction.memoryAdd:
          _memoryValue += _screenValue;
          _feedbackMessage = l10n.memoryGuideFreeAddFeedback(
            _screenValue,
            _memoryValue,
          );
        case MemoryKeyAction.memorySubtract:
          _memoryValue -= _screenValue;
          _feedbackMessage = l10n.memoryGuideFreeSubFeedback(
            _screenValue,
            _memoryValue,
          );
        case MemoryKeyAction.memoryRecall:
          _screenValue = _memoryValue;
          _feedbackMessage = l10n.memoryGuideFreeRecallFeedback(_memoryValue);
        case MemoryKeyAction.memoryClear:
          _memoryValue = 0;
          _feedbackMessage = l10n.memoryGuideFreeClearFeedback;
      }
    });
  }

  void _goToNextStep() {
    if (_stepIndex >= _steps.length - 1) {
      setState(() {
        _allCompleted = true;
        _stepCompleted = false;
      });
      return;
    }
    setState(() => _loadStep(_stepIndex + 1));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final catTheme = context.catTheme;
    final l10n = context.l10n;

    return PopScope(
      child: Scaffold(
        appBar: AppBar(
          title: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(l10n.memoryGuideTitle),
          ),
          actions: [
            TextButton(
              key: const ValueKey('memory_guide_mode_toggle'),
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.symmetric(horizontal: 10),
              ),
              onPressed: () {
                if (_freePractice) {
                  setState(() => _loadStep(0));
                } else {
                  _enterFreePractice();
                }
              },
              child: Text(
                _freePractice
                    ? l10n.memoryGuideModeGuide
                    : l10n.memoryGuideModeFree,
              ),
            ),
            const SizedBox(width: 4),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (!_freePractice && !_allCompleted) ...[
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            l10n.memoryGuideStepProgress(
                              _stepIndex + 1,
                              _steps.length,
                            ),
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: colorScheme.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Text(
                          '${((_stepIndex + (_stepCompleted ? 1 : 0)) * 100 / _steps.length).round()} %',
                          style: AppTypography.numericStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: colorScheme.onSurfaceVariant,
                            useGoogleFonts: false,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value:
                            (_stepIndex + (_stepCompleted ? 1 : 0.15)) /
                            _steps.length,
                        minHeight: 7,
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],
                  if (_allCompleted)
                    _buildCompletionCard(theme, colorScheme)
                  else ...[
                    // Simulador visual de Pantalla + Memoria (M)
                    _buildSimulatorDisplay(theme, colorScheme, catTheme),
                    const SizedBox(height: 12),
                    // Tarjeta de instrucción o controles de práctica libre
                    if (_freePractice)
                      _buildFreePracticeControls(theme, colorScheme)
                    else
                      _buildStepInstructionCard(theme, colorScheme),
                    const SizedBox(height: 14),
                    // Barra interactiva con las 4 teclas reales MC, MR, M+, M−
                    _buildInteractiveMemoryKeys(theme, colorScheme),
                    if (_feedbackMessage != null) ...[
                      const SizedBox(height: 12),
                      _buildFeedbackBanner(theme, colorScheme),
                    ],
                    if (!_freePractice && _stepCompleted) ...[
                      const SizedBox(height: 14),
                      FilledButton.icon(
                        key: const ValueKey('memory_guide_next_step'),
                        onPressed: _goToNextStep,
                        iconAlignment: IconAlignment.end,
                        icon: Icon(
                          _stepIndex == _steps.length - 1
                              ? Icons.check_rounded
                              : Icons.arrow_forward_rounded,
                        ),
                        label: Text(
                          _stepIndex == _steps.length - 1
                              ? l10n.memoryGuideSeeSummary
                              : l10n.memoryGuideNextStep,
                        ),
                      ),
                    ],
                  ],
                  const SizedBox(height: 18),
                  _buildCheatSheetCard(theme, colorScheme),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSimulatorDisplay(
    ThemeData theme,
    ColorScheme colorScheme,
    CatThemeExtension catTheme,
  ) {
    final hasMemory = _memoryValue != 0;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: catTheme.displaySurface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: colorScheme.outline.withValues(alpha: 0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: hasMemory
                      ? colorScheme.primary.withValues(alpha: 0.2)
                      : colorScheme.surfaceContainer,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: hasMemory
                        ? colorScheme.primary
                        : colorScheme.outline.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.memory_rounded,
                      size: 15,
                      color: hasMemory
                          ? colorScheme.primary
                          : colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'M = $_memoryValue',
                        key: const ValueKey('memory_guide_memory_value'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.numericStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: hasMemory
                              ? colorScheme.primary
                              : colorScheme.onSurfaceVariant,
                          useGoogleFonts: false,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                context.l10n.memoryGuideOnScreen,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerRight,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              child: Text(
                '$_screenValue',
                key: ValueKey('memory_guide_screen_$_screenValue'),
                style: AppTypography.numericStyle(
                  fontSize: 38,
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                  useGoogleFonts: false,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepInstructionCard(ThemeData theme, ColorScheme colorScheme) {
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.memoryGuideStepTitle(_stepIndex),
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              l10n.memoryGuideStepInstruction(_stepIndex),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFreePracticeControls(ThemeData theme, ColorScheme colorScheme) {
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.memoryGuideChooseNumber,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ActionChip(
                  key: const ValueKey('free_set_10'),
                  label: const Text('10'),
                  onPressed: () => setState(() => _screenValue = 10),
                ),
                ActionChip(
                  key: const ValueKey('free_set_50'),
                  label: const Text('50'),
                  onPressed: () => setState(() => _screenValue = 50),
                ),
                ActionChip(
                  key: const ValueKey('free_set_100'),
                  label: const Text('100'),
                  onPressed: () => setState(() => _screenValue = 100),
                ),
                ActionChip(
                  key: const ValueKey('free_set_0'),
                  label: Text(l10n.memoryGuideClearZero),
                  onPressed: () => setState(() => _screenValue = 0),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInteractiveMemoryKeys(ThemeData theme, ColorScheme colorScheme) {
    final highlightedAction = (!_freePractice && !_stepCompleted)
        ? _currentStep.requiredAction
        : null;

    return Row(
      children: MemoryKeyAction.values
          .map((action) {
            final isHighlighted = action == highlightedAction;
            final isLast = action == MemoryKeyAction.values.last;
            return Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: isLast ? 0 : 8),
                child: _GuideMemoryKeyButton(
                  key: ValueKey('guide_key_${action.name}'),
                  label: action.label,
                  semanticLabel:
                      '${context.l10n.memoryActionShortTitle(action)} (${action.label})',
                  highlighted: isHighlighted,
                  onPressed: () => _onMemoryKeyTapped(action),
                ),
              ),
            );
          })
          .toList(growable: false),
    );
  }

  Widget _buildFeedbackBanner(ThemeData theme, ColorScheme colorScheme) {
    final bg = _feedbackIsHint
        ? colorScheme.errorContainer.withValues(alpha: 0.55)
        : colorScheme.primary.withValues(alpha: 0.14);
    final fg = _feedbackIsHint ? colorScheme.onSurface : colorScheme.primary;
    final icon = _feedbackIsHint
        ? Icons.info_outline_rounded
        : Icons.check_circle_outline_rounded;

    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        key: const ValueKey('memory_guide_feedback'),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: (_feedbackIsHint ? colorScheme.error : colorScheme.primary)
                .withValues(alpha: 0.45),
          ),
        ),
        child: Row(
          children: [
            ExcludeSemantics(child: Icon(icon, size: 20, color: fg)),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                _feedbackMessage!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompletionCard(ThemeData theme, ColorScheme colorScheme) {
    final l10n = context.l10n;
    return Card(
      key: const ValueKey('memory_guide_completed_card'),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colorScheme.primary.withValues(alpha: 0.18),
              ),
              child: Icon(
                Icons.verified_rounded,
                size: 32,
                color: colorScheme.primary,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              l10n.memoryGuideDoneTitle,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.memoryGuideDoneBody,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                FilledButton.icon(
                  key: const ValueKey('memory_guide_done_button'),
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.check_rounded, size: 18),
                  label: Text(l10n.memoryGuideDoneBack),
                ),
                FilledButton.tonalIcon(
                  key: const ValueKey('memory_guide_free_button'),
                  onPressed: _enterFreePractice,
                  icon: const Icon(Icons.science_outlined, size: 18),
                  label: Text(l10n.memoryGuideDonePractice),
                ),
                OutlinedButton.icon(
                  key: const ValueKey('memory_guide_restart_button'),
                  onPressed: () => setState(() => _loadStep(0)),
                  icon: const Icon(Icons.replay_rounded, size: 18),
                  label: Text(l10n.memoryGuideDoneRestart),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheatSheetCard(ThemeData theme, ColorScheme colorScheme) {
    final l10n = context.l10n;
    final items = <({String key, String meaning})>[
      (key: 'M+', meaning: l10n.memoryGuideCheatAdd),
      (key: 'M−', meaning: l10n.memoryGuideCheatSub),
      (key: 'MR', meaning: l10n.memoryGuideCheatRecall),
      (key: 'MC', meaning: l10n.memoryGuideCheatClear),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              header: true,
              child: Text(
                l10n.memoryGuideCheatSheetTitle,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(height: 10),
            for (final item in items) ...[
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      constraints: const BoxConstraints(minWidth: 44),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: colorScheme.primary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: colorScheme.primary.withValues(alpha: 0.45),
                        ),
                      ),
                      child: Text(
                        item.key,
                        style: theme.textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: colorScheme.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Text(
                          item.meaning,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _GuideMemoryKeyButton extends StatelessWidget {
  const _GuideMemoryKeyButton({
    required this.label,
    required this.semanticLabel,
    required this.highlighted,
    required this.onPressed,
    super.key,
  });

  final String label;
  final String semanticLabel;
  final bool highlighted;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Semantics(
      button: true,
      excludeSemantics: true,
      label: highlighted
          ? '$semanticLabel, ${context.l10n.memoryGuideTapLabel}'
          : semanticLabel,
      child: Material(
        color: highlighted
            ? colorScheme.primary
            : colorScheme.primary.withValues(alpha: 0.13),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: highlighted
                ? colorScheme.primary
                : colorScheme.outline.withValues(alpha: 0.75),
            width: highlighted ? 2.2 : 1.2,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: highlighted
                            ? colorScheme.onPrimary
                            : colorScheme.onSurface,
                      ),
                    ),
                    if (highlighted)
                      Text(
                        context.l10n.memoryGuideTapLabel,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: colorScheme.onPrimary.withValues(alpha: 0.9),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
