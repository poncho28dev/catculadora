/// Tipos de token producidos por el [Lexer] del motor matemático.
enum TokenType {
  number,
  constant,
  function,
  plus,
  minus,
  multiply,
  divide,
  power,
  factorial,
  percent,
  leftParen,
  rightParen,
  eof,
}

/// Unidad léxica inmutable de una expresión matemática.
final class Token {
  const Token({
    required this.type,
    required this.lexeme,
    required this.position,
  });

  final TokenType type;
  final String lexeme;
  final int position;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is Token &&
            other.type == type &&
            other.lexeme == lexeme &&
            other.position == position);
  }

  @override
  int get hashCode => Object.hash(type, lexeme, position);

  @override
  String toString() => 'Token($type, "$lexeme", pos: $position)';
}
