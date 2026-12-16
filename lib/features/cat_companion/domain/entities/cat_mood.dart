/// Estados emocionales reactivos de la mascota desacoplada.
enum CatMood { happy, confused, sleepy, surprised, playful }

/// Eventos de dominio inmutables emitidos de forma asíncrona hacia la mascota
/// sin acoplar el motor matemático ni la UI de la calculadora.
sealed class CatReactionEvent {
  const CatReactionEvent();
}

final class CatCalculationSucceeded extends CatReactionEvent {
  const CatCalculationSucceeded({required this.isLargeMagnitude});

  final bool isLargeMagnitude;
}

final class CatCalculationFailed extends CatReactionEvent {
  const CatCalculationFailed();
}

final class CatUserInteracted extends CatReactionEvent {
  const CatUserInteracted();
}

final class CatPetted extends CatReactionEvent {
  const CatPetted();
}
