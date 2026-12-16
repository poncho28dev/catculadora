import '../models/token.dart';

/// Inserta operadores de multiplicación implícita en patrones válidos:
/// - `2π` -> `2 * π`
/// - `3sin(30)` -> `3 * sin(30)`
/// - `2(3+4)` -> `2 * (3+4)`
/// - `(2+3)(4+5)` -> `(2+3) * (4+5)`
/// - `(2)3` -> `(2) * 3`
/// - `πe` -> `π * e`
/// - `3!2` -> `3! * 2`
///
/// No inserta `*` entre dos números consecutivos (`2 3`), que siguen siendo
/// error de sintaxis.
final class ImplicitMultiplicationPass {
  const ImplicitMultiplicationPass();

  List<Token> apply(List<Token> tokens) {
    if (tokens.length <= 2) {
      return tokens;
    }

    final output = <Token>[];
    for (var i = 0; i < tokens.length; i++) {
      final current = tokens[i];
      if (output.isNotEmpty && _needsImplicitMultiply(output.last, current)) {
        output.add(
          Token(
            type: TokenType.multiply,
            lexeme: '*',
            position: current.position,
          ),
        );
      }
      output.add(current);
    }
    return output;
  }

  bool _needsImplicitMultiply(Token previous, Token next) {
    final nextStartsTerm = switch (next.type) {
      TokenType.constant || TokenType.function || TokenType.leftParen => true,
      TokenType.number => previous.type != TokenType.number,
      _ => false,
    };

    if (!nextStartsTerm) {
      return false;
    }

    return switch (previous.type) {
      TokenType.number ||
      TokenType.constant ||
      TokenType.rightParen ||
      TokenType.factorial ||
      TokenType.percent => true,
      _ => false,
    };
  }
}
