import 'package:decimal/decimal.dart';
import 'package:rational/rational.dart';

import 'math_error.dart';
import 'math_precision.dart';

/// Resultado sellado de evaluar una expresión matemática.
///
/// Garantiza que ningún error de sintaxis, dominio o desbordamiento
/// propague excepciones no controladas hacia la capa de presentación.
sealed class MathResult {
  const MathResult();
}

/// Resultado exitoso con valor decimal mostrado, valor interno y su procedencia
/// (para operaciones encadenadas sin pérdida de precisión) y cadena formateada.
final class MathSuccess extends MathResult {
  MathSuccess({
    required this.value,
    required this.formatted,
    required this.isLargeMagnitude,
    this.origin = exactOrigin,
    Rational? exactValue,
  }) : exactValue = exactValue ?? value.toRational();

  final Decimal value;
  final ValueOrigin origin;
  MathPrecision get precision => origin.precision;

  /// Nombre histórico. Consultar precision antes de asumir exactitud.
  final Rational exactValue;
  final String formatted;

  /// Verdadero cuando `|value| >= 1e6` o se muestra en notación científica positiva.
  /// Permite que la mascota reaccione con estado `surprised`.
  final bool isLargeMagnitude;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is MathSuccess &&
            other.value == value &&
            other.exactValue == exactValue &&
            other.origin == origin &&
            other.formatted == formatted &&
            other.isLargeMagnitude == isLargeMagnitude);
  }

  @override
  int get hashCode =>
      Object.hash(value, origin, exactValue, formatted, isLargeMagnitude);

  @override
  String toString() =>
      'MathSuccess(value: $value, exactValue: $exactValue, '
      'formatted: $formatted, isLargeMagnitude: $isLargeMagnitude)';
}

/// Resultado de error controlado con tipo semántico y clave de mensaje.
final class MathError extends MathResult {
  const MathError({
    required this.type,
    required this.messageKey,
    this.position,
  });

  final MathErrorType type;
  final String messageKey;
  final int? position;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is MathError &&
            other.type == type &&
            other.messageKey == messageKey &&
            other.position == position);
  }

  @override
  int get hashCode => Object.hash(type, messageKey, position);

  @override
  String toString() =>
      'MathError(type: $type, messageKey: $messageKey, position: $position)';
}
