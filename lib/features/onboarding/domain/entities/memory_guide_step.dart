/// Acciones de memoria de la calculadora usadas en la guía interactiva.
///
/// Capa de dominio pura (sin dependencias de Flutter).
enum MemoryKeyAction {
  memoryClear('MC', 'Limpiar memoria'),
  memoryRecall('MR', 'Recuperar memoria'),
  memoryAdd('M+', 'Sumar a memoria'),
  memorySubtract('M−', 'Restar de memoria');

  const MemoryKeyAction(this.label, this.shortTitle);

  final String label;
  final String shortTitle;
}

/// Paso guiado dentro del simulador interactivo de funciones de memoria.
final class MemoryGuideStep {
  const MemoryGuideStep({
    required this.requiredAction,
    required this.title,
    required this.instruction,
    required this.successFeedback,
    required this.screenValue,
    required this.memoryBefore,
    required this.memoryAfter,
    required this.screenAfter,
  });

  final MemoryKeyAction requiredAction;
  final String title;
  final String instruction;
  final String successFeedback;
  final int screenValue;
  final int memoryBefore;
  final int memoryAfter;
  final int screenAfter;

  /// Secuencia práctica de 5 pasos con un escenario cotidiano de compras.
  static const List<MemoryGuideStep> defaultSteps = <MemoryGuideStep>[
    MemoryGuideStep(
      requiredAction: MemoryKeyAction.memoryAdd,
      title: 'Guarda un valor con M+',
      instruction:
          'Imagina que tienes un gasto de 100 en pantalla. Pulsa M+ para sumarlo y guardarlo en la memoria.',
      successFeedback: '¡Listo! La memoria ahora guarda 100.',
      screenValue: 100,
      memoryBefore: 0,
      memoryAfter: 100,
      screenAfter: 100,
    ),
    MemoryGuideStep(
      requiredAction: MemoryKeyAction.memoryAdd,
      title: 'Acumula otro gasto con M+',
      instruction:
          'Ahora calculaste otro gasto de 25. Pulsa M+ de nuevo para acumularlo sin perder los 100 anteriores (100 + 25).',
      successFeedback: '¡Genial! La memoria acumuló 125 automáticamente.',
      screenValue: 25,
      memoryBefore: 100,
      memoryAfter: 125,
      screenAfter: 25,
    ),
    MemoryGuideStep(
      requiredAction: MemoryKeyAction.memorySubtract,
      title: 'Resta un descuento con M−',
      instruction:
          'Recibiste un descuento de 15. Pulsa M− para restarlo directamente del total guardado (125 − 15).',
      successFeedback: '¡Exacto! La memoria quedó en 110.',
      screenValue: 15,
      memoryBefore: 125,
      memoryAfter: 110,
      screenAfter: 15,
    ),
    MemoryGuideStep(
      requiredAction: MemoryKeyAction.memoryRecall,
      title: 'Recupera tu total con MR',
      instruction:
          'Aunque limpies la pantalla (0), tu total sigue guardado. Pulsa MR para traer 110 de vuelta a la pantalla.',
      successFeedback:
          '¡Perfecto! MR trajo 110 a la pantalla para seguir calculando.',
      screenValue: 0,
      memoryBefore: 110,
      memoryAfter: 110,
      screenAfter: 110,
    ),
    MemoryGuideStep(
      requiredAction: MemoryKeyAction.memoryClear,
      title: 'Limpia la memoria con MC',
      instruction:
          'Cuando termines tu cuenta, pulsa MC para vaciar la memoria y dejarla lista en 0.',
      successFeedback: '¡Completado! La memoria volvió a 0.',
      screenValue: 110,
      memoryBefore: 110,
      memoryAfter: 0,
      screenAfter: 110,
    ),
  ];
}
