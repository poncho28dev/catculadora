/// Pasos del recorrido guiado sobre las 4 funciones principales de la calculadora.
///
/// Capa de dominio pura (sin dependencias de Flutter).
enum FeatureTourTarget {
  catCompanion,
  modeToggle,
  displayPanel,
  memoryBar;

  String get title => switch (this) {
    FeatureTourTarget.catCompanion => 'Tu gato interactivo',
    FeatureTourTarget.modeToggle => 'Modo Básico y Científico',
    FeatureTourTarget.displayPanel => 'Resultado en vivo, copia y notas',
    FeatureTourTarget.memoryBar => 'Barra de memoria',
  };

  String get description => switch (this) {
    FeatureTourTarget.catCompanion =>
      'Tócalo cuando quieras para acariciarlo. También reacciona a tus resultados grandes, errores e inactividad.',
    FeatureTourTarget.modeToggle =>
      'Toca aquí para alternar al instante entre la calculadora básica y las funciones científicas (sin, cos, √, xʸ, !).',
    FeatureTourTarget.displayPanel =>
      'Mira la vista previa mientras escribes, mantén presionado para copiar el resultado o toca el ícono de nota tras pulsar = para etiquetar el cálculo y buscarlo en el Historial.',
    FeatureTourTarget.memoryBar =>
      'Usa M+ y M− para acumular valores, MR para recuperar el número guardado y MC para limpiar la memoria.',
  };
}
