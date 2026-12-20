import 'package:decimal/decimal.dart';

/// Formatea un [Decimal] en una representación limpia y reutilizable por el motor.
///
/// - Evita `-0` y elimina ceros decimales a la derecha.
/// - Usa notación estándar para `1e-6 <= |valor| < 1e12`.
/// - Usa notación científica con `E` mayúscula (`1.23E15`, `2.5E-8`) fuera de ese
///   rango para mantener compatibilidad sin ambigüedad con la constante `e`.
final class NumberFormatter {
  const NumberFormatter();

  static final Decimal _scientificUpperBound = Decimal.parse('1e12');
  static final Decimal _scientificLowerBound = Decimal.parse('1e-6');
  static final Decimal _largeMagnitudeThreshold = Decimal.parse('1000000');

  bool isLargeMagnitude(Decimal value) {
    return value.abs() >= _largeMagnitudeThreshold;
  }

  String format(Decimal value) {
    if (value == Decimal.zero) {
      return '0';
    }

    final absValue = value.abs();
    if (absValue >= _scientificUpperBound || absValue < _scientificLowerBound) {
      return _formatScientific(value);
    }

    return _trimTrailingZeros(value.toString());
  }

  String _formatScientific(Decimal value) {
    final isNegative = value < Decimal.zero;
    final absString = value.abs().toString();

    final String digits;
    final int exponent;

    final dotIndex = absString.indexOf('.');
    if (dotIndex == -1) {
      digits = absString;
      exponent = absString.length - 1;
    } else {
      final combined = absString.replaceFirst('.', '');
      final firstNonZero = _firstNonZeroIndex(combined);
      if (firstNonZero == -1) {
        return '0';
      }
      digits = combined.substring(firstNonZero);
      exponent = dotIndex - firstNonZero - 1;
    }

    var adjustedExponent = exponent;
    const maxSignificant = 10;
    final String significant;
    if (digits.length > maxSignificant) {
      final head = digits.substring(0, maxSignificant);
      final nextDigit = digits.codeUnitAt(maxSignificant) - 48;
      if (nextDigit >= 5) {
        final rounded = (BigInt.parse(head) + BigInt.one).toString();
        if (rounded.length > maxSignificant) {
          significant = rounded.substring(0, maxSignificant);
          adjustedExponent += 1;
        } else {
          significant = rounded;
        }
      } else {
        significant = head;
      }
    } else {
      significant = digits;
    }

    final lead = significant[0];
    final fraction = significant.length > 1
        ? _trimTrailingZeros('0.${significant.substring(1)}').substring(1)
        : '';

    final sign = isNegative ? '-' : '';
    return '$sign$lead${fraction}E$adjustedExponent';
  }

  int _firstNonZeroIndex(String text) {
    for (var i = 0; i < text.length; i++) {
      if (text[i] != '0') {
        return i;
      }
    }
    return -1;
  }

  String _trimTrailingZeros(String text) {
    if (!text.contains('.')) {
      return text == '-0' ? '0' : text;
    }
    var end = text.length;
    while (end > 0 && text[end - 1] == '0') {
      end--;
    }
    if (end > 0 && text[end - 1] == '.') {
      end--;
    }
    final trimmed = text.substring(0, end);
    return trimmed == '-0' || trimmed.isEmpty ? '0' : trimmed;
  }
}
