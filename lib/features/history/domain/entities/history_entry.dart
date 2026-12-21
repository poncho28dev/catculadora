import 'package:catculador/core/math_engine/models/math_precision.dart';
import 'package:rational/rational.dart';
import '../../../../core/math_engine/models/angle_unit.dart';

/// Registro inmutable de una evaluación almacenada en el historial local.
final class HistoryEntry {
  const HistoryEntry({
    required this.id,
    required this.expression,
    required this.result,
    required this.angleUnit,
    required this.createdAt,
    this.exactValue,
    this.origin = exactOrigin,
    this.note,
  });

  final int id;
  final String expression;
  final String result;
  final Rational? exactValue;
  final ValueOrigin origin;
  final String? note;
  final AngleUnit angleUnit;
  final DateTime createdAt;

  bool get hasNote => note != null && note!.isNotEmpty;

  static const Object _sentinel = Object();

  HistoryEntry copyWith({Object? note = _sentinel}) {
    return HistoryEntry(
      id: id,
      expression: expression,
      result: result,
      exactValue: exactValue,
      origin: origin,
      note: identical(note, _sentinel) ? this.note : note as String?,
      angleUnit: angleUnit,
      createdAt: createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is HistoryEntry &&
            other.id == id &&
            other.expression == expression &&
            other.result == result &&
            other.exactValue == exactValue &&
            other.origin == origin &&
            other.note == note &&
            other.angleUnit == angleUnit &&
            other.createdAt == createdAt);
  }

  @override
  int get hashCode => Object.hash(
    id,
    expression,
    result,
    exactValue,
    origin,
    note,
    angleUnit,
    createdAt,
  );
}
