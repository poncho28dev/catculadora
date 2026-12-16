/// Estilos configurables de separador de miles y separador decimal para display.
///
/// Solo afecta la visualización en pantalla; internamente el motor matemático
/// mantiene siempre valores `Decimal` canónicos.
enum NumberGroupingStyle {
  commaDot(
    label: '1,234.56',
    description: 'Coma miles · punto decimal',
    thousandsSeparator: ',',
    decimalSeparator: '.',
  ),
  dotComma(
    label: '1.234,56',
    description: 'Punto miles · coma decimal',
    thousandsSeparator: '.',
    decimalSeparator: ',',
  ),
  spaceDot(
    label: '1 234.56',
    description: 'Espacio miles · punto decimal',
    thousandsSeparator: ' ',
    decimalSeparator: '.',
  ),
  spaceComma(
    label: '1 234,56',
    description: 'Espacio miles · coma decimal',
    thousandsSeparator: ' ',
    decimalSeparator: ',',
  ),
  none(
    label: '1234.56',
    description: 'Sin separador de miles',
    thousandsSeparator: '',
    decimalSeparator: '.',
  );

  const NumberGroupingStyle({
    required this.label,
    required this.description,
    required this.thousandsSeparator,
    required this.decimalSeparator,
  });

  final String label;
  final String description;
  final String thousandsSeparator;
  final String decimalSeparator;
}
