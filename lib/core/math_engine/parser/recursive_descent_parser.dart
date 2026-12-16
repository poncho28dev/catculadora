import 'package:decimal/decimal.dart';

import '../models/math_error.dart';
import '../models/token.dart';
import 'ast_node.dart';
import 'input_normalizer.dart';

/// Parser descendente recursivo con precedencia estricta PEMDAS:
///
/// 1. Paréntesis y primarios (`NUMBER`, `CONSTANT`, `FUNCTION(...)`, `√unary`)
/// 2. Operadores postfijos (`!`, `%`)
/// 3. Potenciación (`^`, asociativa a la derecha)
/// 4. Operadores unarios (`+`, `-`)
/// 5. Multiplicación y división (`*`, `/`)
/// 6. Suma y resta (`+`, `-`)
final class RecursiveDescentParser {
  RecursiveDescentParser(this._tokens, {this.autoCloseParentheses = false});

  final List<Token> _tokens;
  final bool autoCloseParentheses;
  var _current = 0;

  AstNode parse() {
    if (_peek().type == TokenType.eof) {
      throw const MathEngineException(
        type: MathErrorType.emptyExpression,
        messageKey: 'math.error.empty_expression',
        position: 0,
      );
    }

    final expression = _parseAdditive();

    if (_peek().type == TokenType.rightParen) {
      throw MathEngineException(
        type: MathErrorType.unbalancedParentheses,
        messageKey: 'math.error.unbalanced_parentheses',
        position: _peek().position,
      );
    }

    if (_peek().type != TokenType.eof) {
      throw MathEngineException(
        type: MathErrorType.syntaxError,
        messageKey: 'math.error.unexpected_token',
        position: _peek().position,
      );
    }

    return expression;
  }

  AstNode _parseAdditive() {
    var node = _parseMultiplicative();

    while (_match(TokenType.plus) || _match(TokenType.minus)) {
      final operatorToken = _previous();
      final right = _parseMultiplicative();
      final op = operatorToken.type == TokenType.plus
          ? BinaryOperator.add
          : BinaryOperator.subtract;
      node = BinaryNode(operator: op, left: node, right: right);
    }

    return node;
  }

  AstNode _parseMultiplicative() {
    var node = _parseUnary();

    while (_match(TokenType.multiply) || _match(TokenType.divide)) {
      final operatorToken = _previous();
      final right = _parseUnary();
      final op = operatorToken.type == TokenType.multiply
          ? BinaryOperator.multiply
          : BinaryOperator.divide;
      node = BinaryNode(operator: op, left: node, right: right);
    }

    return node;
  }

  AstNode _parseUnary() {
    if (_match(TokenType.plus)) {
      return UnaryNode(operator: UnaryOperator.plus, operand: _parseUnary());
    }
    if (_match(TokenType.minus)) {
      return UnaryNode(operator: UnaryOperator.minus, operand: _parseUnary());
    }
    return _parsePower();
  }

  AstNode _parsePower() {
    final base = _parsePostfix();

    if (_match(TokenType.power)) {
      // Asociatividad a la derecha y soporte de exponentes con signo (2^-3, 2^3^2).
      final exponent = _parseUnary();
      return BinaryNode(
        operator: BinaryOperator.power,
        left: base,
        right: exponent,
      );
    }

    return base;
  }

  AstNode _parsePostfix() {
    var node = _parsePrimary();

    while (true) {
      if (_match(TokenType.factorial)) {
        node = PostfixNode(operator: PostfixOperator.factorial, operand: node);
      } else if (_match(TokenType.percent)) {
        node = PostfixNode(operator: PostfixOperator.percent, operand: node);
      } else {
        break;
      }
    }

    return node;
  }

  AstNode _parsePrimary() {
    if (_match(TokenType.number)) {
      final token = _previous();
      final parsed = Decimal.tryParse(token.lexeme);
      if (parsed == null) {
        throw MathEngineException(
          type: MathErrorType.syntaxError,
          messageKey: 'math.error.invalid_number',
          position: token.position,
        );
      }
      return NumberNode(parsed);
    }

    if (_match(TokenType.constant)) {
      return ConstantNode(_previous().lexeme);
    }

    if (_match(TokenType.function)) {
      final fnToken = _previous();
      if (_match(TokenType.leftParen)) {
        final argument = _parseAdditive();
        _consumeRightParen();
        return FunctionNode(name: fnToken.lexeme, argument: argument);
      }

      // `√9` o `sqrt 9` sin paréntesis permitidos para raíz cuadrada.
      if (fnToken.lexeme == 'sqrt') {
        final argument = _parseUnary();
        return FunctionNode(name: 'sqrt', argument: argument);
      }

      throw MathEngineException(
        type: MathErrorType.syntaxError,
        messageKey: 'math.error.expected_parenthesis',
        position: _peek().position,
      );
    }

    if (_match(TokenType.leftParen)) {
      if (_peek().type == TokenType.rightParen) {
        throw MathEngineException(
          type: MathErrorType.syntaxError,
          messageKey: 'math.error.empty_parentheses',
          position: _peek().position,
        );
      }
      final inner = _parseAdditive();
      _consumeRightParen();
      return GroupedNode(inner);
    }

    if (_peek().type == TokenType.rightParen) {
      throw MathEngineException(
        type: MathErrorType.unbalancedParentheses,
        messageKey: 'math.error.unbalanced_parentheses',
        position: _peek().position,
      );
    }

    throw MathEngineException(
      type: MathErrorType.syntaxError,
      messageKey: 'math.error.unexpected_token',
      position: _peek().position,
    );
  }

  void _consumeRightParen() {
    if (_match(TokenType.rightParen)) {
      return;
    }
    if (autoCloseParentheses && _peek().type == TokenType.eof) {
      return;
    }
    throw MathEngineException(
      type: MathErrorType.unbalancedParentheses,
      messageKey: 'math.error.unbalanced_parentheses',
      position: _peek().position,
    );
  }

  bool _match(TokenType type) {
    if (_peek().type == type) {
      _current++;
      return true;
    }
    return false;
  }

  Token _peek() => _tokens[_current];

  Token _previous() => _tokens[_current - 1];
}
