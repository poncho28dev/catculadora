import 'package:decimal/decimal.dart';

enum UnaryOperator { plus, minus }

enum PostfixOperator { factorial, percent }

enum BinaryOperator { add, subtract, multiply, divide, power }

/// Árbol de Sintaxis Abstracta (AST) inmutable del motor matemático.
sealed class AstNode {
  const AstNode();
}

final class NumberNode extends AstNode {
  const NumberNode(this.value);

  final Decimal value;
}

final class ConstantNode extends AstNode {
  const ConstantNode(this.name);

  final String name;
}

final class UnaryNode extends AstNode {
  const UnaryNode({required this.operator, required this.operand});

  final UnaryOperator operator;
  final AstNode operand;
}

final class PostfixNode extends AstNode {
  const PostfixNode({required this.operator, required this.operand});

  final PostfixOperator operator;
  final AstNode operand;
}

final class BinaryNode extends AstNode {
  const BinaryNode({
    required this.operator,
    required this.left,
    required this.right,
  });

  final BinaryOperator operator;
  final AstNode left;
  final AstNode right;
}

final class FunctionNode extends AstNode {
  const FunctionNode({required this.name, required this.argument});

  final String name;
  final AstNode argument;
}

/// Representa una subexpresión explícitamente encerrada entre paréntesis.
///
/// Permite distinguir `200 + 10%` (porcentaje relativo = `220`)
/// de `200 + (10%)` (porcentaje directo = `200.1`).
final class GroupedNode extends AstNode {
  const GroupedNode(this.inner);

  final AstNode inner;
}
