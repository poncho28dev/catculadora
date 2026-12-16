import '../../../settings/domain/entities/number_grouping_style.dart';

/// Formatea números para visualización en pantalla según [NumberGroupingStyle]
/// (separador de miles y separador decimal configurables) sin alterar el valor
/// crudo reutilizable por el motor matemático.
final class FormatDisplayNumberUseCase {
  const FormatDisplayNumberUseCase();

  String call(
    String rawNumber, {
    NumberGroupingStyle style = NumberGroupingStyle.commaDot,
  }) {
    if (rawNumber.isEmpty) {
      return rawNumber;
    }

    // En notación científica (`1.25E15`) solo adaptamos el separador decimal si aplica.
    if (rawNumber.contains('E') || rawNumber.contains('e')) {
      return style.decimalSeparator == '.'
          ? rawNumber
          : rawNumber.replaceFirst('.', style.decimalSeparator);
    }

    final isNegative = rawNumber.startsWith('-');
    final unsigned = isNegative ? rawNumber.substring(1) : rawNumber;
    final parts = unsigned.split('.');
    final intPart = parts[0];

    if (!_isAllDigits(intPart)) {
      return rawNumber;
    }

    final buffer = StringBuffer();
    if (isNegative) {
      buffer.write('-');
    }

    if (style.thousandsSeparator.isEmpty || intPart.length <= 3) {
      buffer.write(intPart);
    } else {
      final remainder = intPart.length % 3;
      if (remainder > 0) {
        buffer.write(intPart.substring(0, remainder));
        if (intPart.length > remainder) {
          buffer.write(style.thousandsSeparator);
        }
      }

      for (var i = remainder; i < intPart.length; i += 3) {
        buffer.write(intPart.substring(i, i + 3));
        if (i + 3 < intPart.length) {
          buffer.write(style.thousandsSeparator);
        }
      }
    }

    if (parts.length > 1) {
      buffer
        ..write(style.decimalSeparator)
        ..write(parts[1]);
    }

    return buffer.toString();
  }

  bool _isAllDigits(String text) {
    for (var i = 0; i < text.length; i++) {
      final code = text.codeUnitAt(i);
      if (code < 48 || code > 57) {
        return false;
      }
    }
    return text.isNotEmpty;
  }
}
