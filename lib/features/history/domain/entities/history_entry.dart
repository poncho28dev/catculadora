import '../../../../core/math_engine/models/angle_unit.dart';

/// Registro inmutable de una evaluación almacenada en el historial local.
final class HistoryEntry {
  const HistoryEntry({
    required this.id,
    required this.expression,
    required this.result,
    required this.angleUnit,
    required this.createdAt,
  });

  final int id;
  final String expression;
  final String result;
  final AngleUnit angleUnit;
  final DateTime createdAt;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is HistoryEntry &&
            other.id == id &&
            other.expression == expression &&
            other.result == result &&
            other.angleUnit == angleUnit &&
            other.createdAt == createdAt);
  }

  @override
  int get hashCode => Object.hash(id, expression, result, angleUnit, createdAt);
}
