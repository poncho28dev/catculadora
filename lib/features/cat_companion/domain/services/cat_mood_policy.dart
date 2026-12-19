import '../entities/cat_mood.dart';

/// Transición pura calculada por [CatMoodPolicy] para un evento de dominio.
final class CatMoodTransition {
  const CatMoodTransition({
    required this.nextMood,
    this.autoRevertAfter,
    this.resetSleepTimer = true,
  });

  final CatMood nextMood;

  /// Si no es nulo, el controlador volverá a [CatMood.happy] tras este lapso.
  final Duration? autoRevertAfter;

  /// Reinicia el contador de inactividad hacia [CatMood.sleepy].
  final bool resetSleepTimer;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is CatMoodTransition &&
            other.nextMood == nextMood &&
            other.autoRevertAfter == autoRevertAfter &&
            other.resetSleepTimer == resetSleepTimer);
  }

  @override
  int get hashCode => Object.hash(nextMood, autoRevertAfter, resetSleepTimer);
}

/// Reglas puras (Dart puro, 0 imports de Flutter) para las transiciones
/// emocionales de la mascota desacoplada.
final class CatMoodPolicy {
  const CatMoodPolicy({
    this.inactivityTimeout = const Duration(seconds: 35),
    this.playfulDuration = const Duration(milliseconds: 2200),
    this.surprisedDuration = const Duration(milliseconds: 3000),
  });

  final Duration inactivityTimeout;
  final Duration playfulDuration;
  final Duration surprisedDuration;

  bool isMoodEnabled(CatMood mood, Set<CatMood> disabledMoods) =>
      mood.isBaseMood || !disabledMoods.contains(mood);

  CatMoodTransition nextFor(
    CatMood current,
    CatReactionEvent event, {
    Set<CatMood> disabledMoods = const <CatMood>{},
  }) {
    final safeCurrent = isMoodEnabled(current, disabledMoods)
        ? current
        : CatMood.happy;

    final raw = switch (event) {
      CatCalculationSucceeded(:final isLargeMagnitude) =>
        isLargeMagnitude
            ? CatMoodTransition(
                nextMood: CatMood.surprised,
                autoRevertAfter: surprisedDuration,
              )
            : const CatMoodTransition(nextMood: CatMood.happy),
      CatCalculationFailed() => const CatMoodTransition(
        nextMood: CatMood.confused,
      ),
      CatPetted() => CatMoodTransition(
        nextMood: CatMood.playful,
        autoRevertAfter: playfulDuration,
      ),
      CatUserInteracted() =>
        safeCurrent == CatMood.sleepy || safeCurrent == CatMood.confused
            ? const CatMoodTransition(nextMood: CatMood.happy)
            : CatMoodTransition(nextMood: safeCurrent),
    };

    if (isMoodEnabled(raw.nextMood, disabledMoods)) {
      return raw;
    }

    final fallbackMood = event is CatPetted ? safeCurrent : CatMood.happy;
    return CatMoodTransition(
      nextMood: fallbackMood,
      resetSleepTimer: raw.resetSleepTimer,
    );
  }
}
