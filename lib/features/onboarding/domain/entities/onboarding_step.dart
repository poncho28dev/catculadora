/// Pasos del flujo de bienvenida inicial de Catculadora.
///
/// Capa de dominio pura (sin dependencias de Flutter).
enum OnboardingStep {
  welcome,
  features,
  personalize;

  String get title => switch (this) {
    OnboardingStep.welcome => '¡Bienvenido a Catculadora!',
    OnboardingStep.features => 'Precisión y orden en cada cálculo',
    OnboardingStep.personalize => 'Hazla tuya',
  };

  String get subtitle => switch (this) {
    OnboardingStep.welcome =>
      'Tu calculadora exacta, sin anuncios y de cálculo 100 % offline, acompañada por un gato interactivo que reacciona a tus resultados.',
    OnboardingStep.features =>
      'Alterna entre modo Básico y Científico, usa teclas de memoria y recupera tus operaciones en el historial local.',
    OnboardingStep.personalize =>
      'Ajusta tu tema favorito, los sonidos o el Modo Profesional. Todo está incluido y podrás cambiarlo cuando quieras en Ajustes.',
  };

  bool get isFirst => index == 0;
  bool get isLast => index == OnboardingStep.values.length - 1;
}
