import 'package:catculador/core/math_engine/models/math_precision.dart';
import 'package:rational/rational.dart';
import '../entities/history_entry.dart';

/// Contrato de persistencia local para el historial con búsqueda y reutilización.
abstract interface class HistoryRepository {
  Future<List<HistoryEntry>> getEntries({
    String query = '',
    int offset = 0,
    int? limit,
  });
  Future<HistoryEntry> saveEntry({
    required String expression,
    required String result,
    required String angleUnitCode,
    Rational? exactValue,
    ValueOrigin origin = exactOrigin,
    String? note,
  });
  Future<void> updateEntryNote(int id, String? note);
  Future<void> deleteEntry(int id);
  Future<void> clearAll();
}
