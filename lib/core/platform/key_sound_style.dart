/// Estilos de sonido 100 % offline disponibles para las teclas.
enum KeySoundStyle {
  classic(isPro: false),
  soft(isPro: true),
  mechanical(isPro: true),
  marimba(isPro: true);

  const KeySoundStyle({required this.isPro});

  final bool isPro;
}
