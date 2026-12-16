/// Unidad angular utilizada por las funciones trigonométricas del motor.
enum AngleUnit {
  degrees('DEG'),
  radians('RAD');

  const AngleUnit(this.label);

  final String label;
}
