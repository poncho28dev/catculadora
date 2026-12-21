import 'package:catculador/core/math_engine/models/math_precision.dart';
import 'package:characters/characters.dart';
import 'package:rational/rational.dart';
import '../../../core/math_engine/models/angle_unit.dart';
import '../domain/entities/history_entry.dart';
import '../domain/repositories/history_repository.dart';
import 'history_database.dart';

/// Longitud máxima permitida para una nota de operación en el historial.
const int kMaxHistoryNoteLength = 120;

/// Normaliza una nota recortando espacios y convirtiendo cadenas vacías a `null`.
String? normalizeHistoryNote(String? raw) {
  final trimmed = raw?.trim();
  if (trimmed == null || trimmed.isEmpty) {
    return null;
  }
  if (trimmed.length > kMaxHistoryNoteLength) {
    return trimmed.characters.take(kMaxHistoryNoteLength).toString();
  }
  return trimmed;
}

/// Repositorio en memoria útil para pruebas deterministas y entornos sin SQLite nativo.
final class InMemoryHistoryRepository implements HistoryRepository {
  final List<HistoryEntry> _entries = <HistoryEntry>[];
  var _nextId = 1;

  @override
  Future<List<HistoryEntry>> getEntries({
    String query = '',
    int offset = 0,
    int? limit,
  }) async {
    final normalized = query.trim().toLowerCase();
    final filtered = normalized.isEmpty
        ? _entries
        : _entries.where(
            (entry) =>
                entry.expression.toLowerCase().contains(normalized) ||
                entry.result.toLowerCase().contains(normalized) ||
                (entry.note?.toLowerCase().contains(normalized) ?? false),
          );
    final page = filtered.skip(offset);
    return (limit == null ? page : page.take(limit)).toList(growable: false);
  }

  @override
  Future<HistoryEntry> saveEntry({
    required String expression,
    required String result,
    required String angleUnitCode,
    Rational? exactValue,
    ValueOrigin origin = exactOrigin,
    String? note,
  }) async {
    final entry = HistoryEntry(
      id: _nextId++,
      expression: expression,
      result: result,
      exactValue: exactValue,
      origin: origin,
      note: normalizeHistoryNote(note),
      angleUnit: _parseAngleUnit(angleUnitCode),
      createdAt: DateTime.now(),
    );
    _entries.insert(0, entry);
    return entry;
  }

  @override
  Future<void> updateEntryNote(int id, String? note) async {
    final index = _entries.indexWhere((entry) => entry.id == id);
    if (index == -1) throw StateError('History entry deleted');
    _entries[index] = _entries[index].copyWith(
      note: normalizeHistoryNote(note),
    );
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
  Future<List<HistoryEntry>> getEntries({
    String query = '',
    int offset = 0,
    int? limit,
  }) async {
    final db = await _database.database;
    // instr trata los símbolos % y _ como caracteres literales.
    final needle = query.trim().toLowerCase();
    final rows = await db.query(
      HistoryDatabase.tableName,
      where: needle.isEmpty
          ? null
          : 'instr(lower(expression), ?) OR instr(lower(result), ?) OR instr(note_search, ?)',
      whereArgs: needle.isEmpty ? null : [needle, needle, needle],
      orderBy: 'created_at DESC, id DESC',
      limit: limit,
      offset: offset == 0 ? null : offset,
    );
    return rows.map(_fromMap).toList(growable: false);
  }

  @override
  Future<HistoryEntry> saveEntry({
    required String expression,
    required String result,
    required String angleUnitCode,
    Rational? exactValue,
    ValueOrigin origin = exactOrigin,
    String? note,
  }) async {
    final db = await _database.database;
    final now = DateTime.now();
    final normalizedNote = normalizeHistoryNote(note);

    final id = await db.insert(HistoryDatabase.tableName, <String, Object?>{
      'expression': expression,
      'result': result,
      'exact_numerator': exactValue?.numerator.toString(),
      'precision_kind': origin.precision.name,
      'root_numerator': origin.radicand?.numerator.toString(),
      'root_denominator': origin.radicand?.denominator.toString(),
      'exact_denominator': exactValue?.denominator.toString(),
      'note': normalizedNote,
      'note_search': normalizedNote?.toLowerCase(),
      'angle_unit': angleUnitCode,
      'created_at': now.millisecondsSinceEpoch,
    });

    return HistoryEntry(
      id: id,
      expression: expression,
      result: result,
      exactValue: exactValue,
      origin: origin,
      note: normalizedNote,
      angleUnit: _parseAngleUnit(angleUnitCode),
      createdAt: now,
    );
  }

  @override
  Future<void> updateEntryNote(int id, String? note) async {
    final db = await _database.database;
    final normalized = normalizeHistoryNote(note);
    final updated = await db.update(
      HistoryDatabase.tableName,
      <String, Object?>{
        'note': normalized,
        'note_search': normalized?.toLowerCase(),
      },
      where: 'id = ?',
      whereArgs: <Object>[id],
    );
    if (updated != 1) throw StateError('History entry deleted');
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

  // Las filas previas a v5 no distinguen las aproximaciones científicas.
  ValueOrigin _readOrigin(Map<String, Object?> map) {
    final kind = map['precision_kind'];
    if (kind == MathPrecision.exact.name) return exactOrigin;
    if (kind == MathPrecision.symbolic.name) {
      final n = BigInt.tryParse(map['root_numerator'] as String? ?? '');
      final d = BigInt.tryParse(map['root_denominator'] as String? ?? '');
      if (n != null && n > BigInt.zero && d != null && d > BigInt.zero) {
        return (precision: MathPrecision.symbolic, radicand: Rational(n, d));
      }
    }
    return approximateOrigin;
  }

  HistoryEntry _fromMap(Map<String, Object?> map) {
    final n = BigInt.tryParse(map['exact_numerator'] as String? ?? '');
    final d = BigInt.tryParse(map['exact_denominator'] as String? ?? '');
    return HistoryEntry(
      origin: _readOrigin(map),
      exactValue: n != null && d != null && d > BigInt.zero
          ? Rational(n, d)
          : null,
      note: normalizeHistoryNote(map['note'] as String?),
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
