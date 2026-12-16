import '../entities/history_entry.dart';

/// Contrato de persistencia local para el historial con búsqueda y reutilización.
abstract interface class HistoryRepository {
  Future<List<HistoryEntry>> getEntries({String query = ''});
  Future<HistoryEntry> saveEntry({
    required String expression,
    required String result,
    required String angleUnitCode,
  });
  Future<void> deleteEntry(int id);
  Future<void> clearAll();
}
