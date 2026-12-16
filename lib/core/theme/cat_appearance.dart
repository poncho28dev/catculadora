/// Variantes de color de pelaje seleccionables libremente por el usuario
/// (Dart puro, usable en `domain`, independiente del tema Claro/Oscuro).
enum CatAppearance {
  blackCat('Negro', 'Gato negro'),
  whiteCat('Blanco', 'Gato blanco'),
  orangeCat('Naranja', 'Gato naranja'),
  grayCat('Gris', 'Gato gris'),
  siameseCat('Siamés', 'Gato siamés'),
  calicoCat('Calicó', 'Gato calicó');

  const CatAppearance(this.shortLabel, this.semanticName);

  final String shortLabel;
  final String semanticName;
}
