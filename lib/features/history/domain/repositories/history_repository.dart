import 'package:rational/rational.dart';
import '../entities/history_entry.dart';

/// Contrato de persistencia local para el historial con búsqueda y reutilización.
abstract interface class HistoryRepository {
  Future<List<HistoryEntry>> getEntries({String query = ''});
  Future<HistoryEntry> saveEntry({
    required String expression,
    required String result,
    required String angleUnitCode,
    Rational? exactValue,
    String? note,
  });
  Future<void> updateEntryNote(int id, String? note);
  Future<void> deleteEntry(int id);
  Future<void> clearAll();
}
