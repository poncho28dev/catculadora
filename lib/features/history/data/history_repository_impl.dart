import 'package:rational/rational.dart';
import '../../../core/math_engine/models/angle_unit.dart';
import '../domain/entities/history_entry.dart';
import '../domain/repositories/history_repository.dart';
import 'history_database.dart';

/// Repositorio en memoria útil para pruebas deterministas y entornos sin SQLite nativo.
final class InMemoryHistoryRepository implements HistoryRepository {
  final List<HistoryEntry> _entries = <HistoryEntry>[];
  var _nextId = 1;

  @override
  Future<List<HistoryEntry>> getEntries({String query = ''}) async {
    final normalized = query.trim().toLowerCase();
    final filtered = normalized.isEmpty
        ? _entries
        : _entries.where(
            (entry) =>
                entry.expression.toLowerCase().contains(normalized) ||
                entry.result.toLowerCase().contains(normalized),
          );
    return filtered.toList(growable: false);
  }

  @override
  Future<HistoryEntry> saveEntry({
    required String expression,
    required String result,
    required String angleUnitCode,
    Rational? exactValue,
  }) async {
    final entry = HistoryEntry(
      id: _nextId++,
      expression: expression,
      result: result,
      exactValue: exactValue,
      angleUnit: _parseAngleUnit(angleUnitCode),
      createdAt: DateTime.now(),
    );
    _entries.insert(0, entry);
    return entry;
  }

  @override
  Future<void> deleteEntry(int id) async {
    _entries.removeWhere((entry) => entry.id == id);
  }

  @override
  Future<void> clearAll() async {
    _entries.clear();
  }
}

/// Implementación persistente 100 % offline sobre SQLite (`sqflite`).
final class SqliteHistoryRepository implements HistoryRepository {
  const SqliteHistoryRepository(this._database);

  final HistoryDatabase _database;

  @override
  Future<List<HistoryEntry>> getEntries({String query = ''}) async {
    final db = await _database.database;
    final trimmed = query.trim();

    final rows = trimmed.isEmpty
        ? await db.query(
            HistoryDatabase.tableName,
            orderBy: 'created_at DESC, id DESC',
            limit: 500,
          )
        : await db.query(
            HistoryDatabase.tableName,
            where: 'expression LIKE ? OR result LIKE ?',
            whereArgs: <Object>['%$trimmed%', '%$trimmed%'],
            orderBy: 'created_at DESC, id DESC',
            limit: 500,
          );

    return rows.map(_fromMap).toList(growable: false);
  }

  @override
  Future<HistoryEntry> saveEntry({
    required String expression,
    required String result,
    required String angleUnitCode,
    Rational? exactValue,
  }) async {
    final db = await _database.database;
    final now = DateTime.now();

    final id = await db.insert(HistoryDatabase.tableName, <String, Object?>{
      'expression': expression,
      'result': result,
      'exact_numerator': exactValue?.numerator.toString(),
      'exact_denominator': exactValue?.denominator.toString(),
      'angle_unit': angleUnitCode,
      'created_at': now.millisecondsSinceEpoch,
    });

    return HistoryEntry(
      id: id,
      expression: expression,
      result: result,
      exactValue: exactValue,
      angleUnit: _parseAngleUnit(angleUnitCode),
      createdAt: now,
    );
  }

  @override
  Future<void> deleteEntry(int id) async {
    final db = await _database.database;
    await db.delete(
      HistoryDatabase.tableName,
      where: 'id = ?',
      whereArgs: <Object>[id],
    );
  }

  @override
  Future<void> clearAll() async {
    final db = await _database.database;
    await db.delete(HistoryDatabase.tableName);
  }

  HistoryEntry _fromMap(Map<String, Object?> map) {
    final n = BigInt.tryParse(map['exact_numerator'] as String? ?? '');
    final d = BigInt.tryParse(map['exact_denominator'] as String? ?? '');
    return HistoryEntry(
      exactValue: n != null && d != null && d > BigInt.zero
          ? Rational(n, d)
          : null,
      id: map['id']! as int,
      expression: map['expression']! as String,
      result: map['result']! as String,
      angleUnit: _parseAngleUnit(map['angle_unit']! as String),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']! as int),
    );
  }
}

AngleUnit _parseAngleUnit(String code) {
  return AngleUnit.values.firstWhere(
    (unit) => unit.name == code || unit.label == code,
    orElse: () => AngleUnit.degrees,
  );
}
