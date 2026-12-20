import '../models/math_error.dart';
import '../models/math_result.dart';

/// Excepción interna utilizada por el pipeline del motor matemático.
///
/// Nunca debe escapar fuera de [MathEngineService]; siempre se convierte
/// en una instancia de [MathError].
final class MathEngineException implements Exception {
  const MathEngineException({
    required this.type,
    required this.messageKey,
    this.position,
  });

  final MathErrorType type;
  final String messageKey;
  final int? position;

  MathError toMathError() =>
      MathError(type: type, messageKey: messageKey, position: position);
}

/// Normaliza símbolos Unicode de calculadora a su forma canónica de análisis,
/// conservando `π` y `√` como símbolos unitarios para evitar colisiones léxicas
/// (por ejemplo `πe` o `√9`).
final class InputNormalizer {
  const InputNormalizer();

  String normalize(String raw) {
    final normalizedInverse = raw
        .replaceAll('sin⁻¹', 'asin')
        .replaceAll('cos⁻¹', 'acos')
        .replaceAll('tan⁻¹', 'atan');
    final buffer = StringBuffer();
    for (var i = 0; i < normalizedInverse.length; i++) {
      final char = normalizedInverse[i];
      switch (char) {
        case '×':
        case '·':
        case '✕':
          buffer.write('*');
        case '÷':
          buffer.write('/');
        case '−':
        case '–':
        case '—':
          buffer.write('-');
        default:
          buffer.write(char);
      }
    }
    return buffer.toString();
  }
}
