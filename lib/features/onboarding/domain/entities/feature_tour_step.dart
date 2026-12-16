/// Pasos del recorrido guiado sobre las funciones principales de la calculadora.
///
/// Capa de dominio pura (sin dependencias de Flutter).
enum FeatureTourTarget {
  catCompanion,
  modeToggle,
  displayPanel,
  memoryBar,
  headerActions;

  String get title => switch (this) {
    FeatureTourTarget.catCompanion => 'Tu gato interactivo',
    FeatureTourTarget.modeToggle => 'Modo Básico y Científico',
    FeatureTourTarget.displayPanel => 'Resultado en vivo y copia rápida',
    FeatureTourTarget.memoryBar => 'Barra de memoria',
    FeatureTourTarget.headerActions => 'Historial y Ajustes',
  };

  String get description => switch (this) {
    FeatureTourTarget.catCompanion =>
      'Tócalo cuando quieras para acariciarlo. También reacciona a tus resultados grandes, errores e inactividad.',
    FeatureTourTarget.modeToggle =>
      'Toca aquí para alternar al instante entre la calculadora básica y las funciones científicas (sin, cos, √, xʸ, !).',
    FeatureTourTarget.displayPanel =>
      'Mira la vista previa exacta mientras escribes. Mantén presionada esta pantalla para copiar el resultado.',
    FeatureTourTarget.memoryBar =>
      'Usa M+ y M− para acumular valores, MR para recuperar el número guardado y MC para limpiar la memoria.',
    FeatureTourTarget.headerActions =>
      'Abre tu Historial local para buscar y reutilizar cálculos, o entra a Ajustes para personalizar tema, gato, sonido y formato numérico.',
  };
}
