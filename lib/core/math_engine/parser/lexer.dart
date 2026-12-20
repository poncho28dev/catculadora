import '../models/math_error.dart';
import '../models/token.dart';
import 'input_normalizer.dart';

/// Analizador léxico para expresiones matemáticas básicas y científicas.
///
/// Convención para `e` vs `E`:
/// - `e` (minúscula) representa siempre la constante de Euler.
/// - `E` (mayúscula) dentro de un literal numérico seguido de exponente
///   (por ejemplo `1.5E-4` o `2E12`) representa notación científica.
final class Lexer {
  const Lexer();

  static const Set<String> _functions = {
    'sin',
    'cos',
    'tan',
    'asin',
    'acos',
    'atan',
    'ln',
    'log',
    'sqrt',
  };

  List<Token> tokenize(
    String input, {
    Set<String> variableNames = const <String>{},
  }) {
    final tokens = <Token>[];
    var index = 0;

    while (index < input.length) {
      final char = input[index];

      if (_isWhitespace(char)) {
        index++;
        continue;
      }

      if (_isDigit(char) || char == '.') {
        final result = _readNumber(input, index);
        tokens.add(result.token);
        index = result.nextIndex;
        continue;
      }

      if (char == 'π') {
        tokens.add(
          Token(type: TokenType.constant, lexeme: 'pi', position: index),
        );
        index++;
        continue;
      }

      if (char == '√') {
        tokens.add(
          Token(type: TokenType.function, lexeme: 'sqrt', position: index),
        );
        index++;
        continue;
      }

      if (_isAsciiLetter(char)) {
        final result = _readIdentifier(
          input,
          index,
          variableNames: variableNames,
        );
        tokens.add(result.token);
        index = result.nextIndex;
        continue;
      }

      switch (char) {
        case '+':
          tokens.add(Token(type: TokenType.plus, lexeme: '+', position: index));
        case '-':
          tokens.add(
            Token(type: TokenType.minus, lexeme: '-', position: index),
          );
        case '*':
          tokens.add(
            Token(type: TokenType.multiply, lexeme: '*', position: index),
          );
        case '/':
          tokens.add(
            Token(type: TokenType.divide, lexeme: '/', position: index),
          );
        case '^':
          tokens.add(
            Token(type: TokenType.power, lexeme: '^', position: index),
          );
        case '!':
          tokens.add(
            Token(type: TokenType.factorial, lexeme: '!', position: index),
          );
        case '%':
          tokens.add(
            Token(type: TokenType.percent, lexeme: '%', position: index),
          );
        case '(':
          tokens.add(
            Token(type: TokenType.leftParen, lexeme: '(', position: index),
          );
        case ')':
          tokens.add(
            Token(type: TokenType.rightParen, lexeme: ')', position: index),
          );
        default:
          throw MathEngineException(
            type: MathErrorType.syntaxError,
            messageKey: 'math.error.unexpected_character',
            position: index,
          );
      }
      index++;
    }

    tokens.add(Token(type: TokenType.eof, lexeme: '', position: input.length));
    return tokens;
  }

  ({Token token, int nextIndex}) _readNumber(String input, int start) {
    var index = start;
    var hasDot = false;
    var digitCount = 0;

    while (index < input.length) {
      final char = input[index];
      if (_isDigit(char)) {
        digitCount++;
        index++;
      } else if (char == '.') {
        if (hasDot) {
          throw MathEngineException(
            type: MathErrorType.syntaxError,
            messageKey: 'math.error.invalid_number',
            position: index,
          );
        }
        hasDot = true;
        index++;
      } else {
        break;
      }
    }

    if (digitCount == 0) {
      throw MathEngineException(
        type: MathErrorType.syntaxError,
        messageKey: 'math.error.invalid_number',
        position: start,
      );
    }

    // Notación científica explícita solo con 'E' mayúscula (p. ej. 1.5E-6, 2E12).
    if (index < input.length && input[index] == 'E') {
      var expIndex = index + 1;
      if (expIndex < input.length &&
          (input[expIndex] == '+' || input[expIndex] == '-')) {
        expIndex++;
      }
      final expDigitsStart = expIndex;
      while (expIndex < input.length && _isDigit(input[expIndex])) {
        expIndex++;
      }
      if (expIndex > expDigitsStart) {
        index = expIndex;
      } else {
        throw MathEngineException(
          type: MathErrorType.syntaxError,
          messageKey: 'math.error.invalid_scientific_notation',
          position: index,
        );
      }
    }

    return (
      token: Token(
        type: TokenType.number,
        lexeme: input.substring(start, index),
        position: start,
      ),
      nextIndex: index,
    );
  }

  ({Token token, int nextIndex}) _readIdentifier(
    String input,
    int start, {
    Set<String> variableNames = const <String>{},
  }) {
    var index = start;
    while (index < input.length && _isAsciiLetter(input[index])) {
      index++;
    }

    final raw = input.substring(start, index);
    final lower = raw.toLowerCase();

    if (variableNames.contains(raw)) {
      return (
        token: Token(type: TokenType.constant, lexeme: raw, position: start),
        nextIndex: index,
      );
    }

    if (_functions.contains(lower)) {
      return (
        token: Token(type: TokenType.function, lexeme: lower, position: start),
        nextIndex: index,
      );
    }

    if (lower == 'pi') {
      return (
        token: Token(type: TokenType.constant, lexeme: 'pi', position: start),
        nextIndex: index,
      );
    }

    if (raw == 'e') {
      return (
        token: Token(type: TokenType.constant, lexeme: 'e', position: start),
        nextIndex: index,
      );
    }

    throw MathEngineException(
      type: MathErrorType.syntaxError,
      messageKey: 'math.error.unknown_identifier',
      position: start,
    );
  }

  bool _isWhitespace(String char) =>
      char == ' ' || char == '\t' || char == '\n' || char == '\r';

  bool _isDigit(String char) {
    final code = char.codeUnitAt(0);
    return code >= 48 && code <= 57;
  }

  bool _isAsciiLetter(String char) {
    final code = char.codeUnitAt(0);
    return (code >= 65 && code <= 90) || (code >= 97 && code <= 122);
  }
}
