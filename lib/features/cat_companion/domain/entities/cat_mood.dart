/// Estados emocionales reactivos de la mascota desacoplada.
enum CatMood {
  happy(
    displayName: 'Feliz',
    shortDescription:
        'Estado normal al calcular o cuando regresas a usar la app.',
  ),
  confused(
    displayName: 'Confundido',
    shortDescription:
        'Aparece ante un error matemático (división entre cero o sintaxis).',
  ),
  sleepy(
    displayName: 'Dormido',
    shortDescription: 'Se queda dormido tras 35 segundos sin actividad.',
  ),
  surprised(
    displayName: 'Sorprendido',
    shortDescription:
        'Reacciona cuando obtienes resultados de 1,000,000 o más.',
  ),
  playful(
    displayName: 'Juguetón',
    shortDescription: 'Se activa cuando tocas o acaricias al gato en pantalla.',
  );

  const CatMood({required this.displayName, required this.shortDescription});

  final String displayName;
  final String shortDescription;

  /// Estados reactivos que el usuario puede activar o desactivar individualmente
  /// o en conjunto (`happy` actúa siempre como estado base de reposo).
  static const Set<CatMood> reactiveMoods = <CatMood>{
    CatMood.confused,
    CatMood.sleepy,
    CatMood.surprised,
    CatMood.playful,
  };

  /// Verdadero únicamente para [CatMood.happy], expresión de reposo por defecto.
  bool get isBaseMood => this == CatMood.happy;
}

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
