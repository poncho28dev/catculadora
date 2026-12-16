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

  CatMoodTransition nextFor(CatMood current, CatReactionEvent event) {
    return switch (event) {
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
        current == CatMood.sleepy || current == CatMood.confused
            ? const CatMoodTransition(nextMood: CatMood.happy)
            : CatMoodTransition(nextMood: current),
    };
  }
}
