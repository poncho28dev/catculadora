import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:rational/rational.dart';

import '../../../../core/math_engine/models/angle_unit.dart';
import '../../data/history_repository_impl.dart';
import '../../domain/entities/history_entry.dart';
import '../../domain/repositories/history_repository.dart';

final historyRepositoryProvider = Provider<HistoryRepository>((ref) {
  return InMemoryHistoryRepository();
});

final class HistorySearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) {
    state = query;
  }

  void clear() {
    state = '';
  }
}

final historySearchQueryProvider =
    NotifierProvider<HistorySearchQueryNotifier, String>(
      HistorySearchQueryNotifier.new,
    );

/// Controlador reactivo del historial persistente con búsqueda instantánea.
final class HistoryController extends AsyncNotifier<List<HistoryEntry>> {
  @override
  Future<List<HistoryEntry>> build() {
    final repository = ref.watch(historyRepositoryProvider);
    final query = ref.watch(historySearchQueryProvider);
    return repository.getEntries(query: query);
  }

  Future<HistoryEntry> addEntry({
    required String expression,
    required String result,
    required AngleUnit angleUnit,
    Rational? exactValue,
    String? note,
  }) async {
    final repository = ref.read(historyRepositoryProvider);
    final entry = await repository.saveEntry(
      expression: expression,
      result: result,
      exactValue: exactValue,
      note: note,
      angleUnitCode: angleUnit.name,
    );
    await _reload();
    return entry;
  }

  Future<void> updateEntryNote(int id, String? note) async {
    final repository = ref.read(historyRepositoryProvider);
    await repository.updateEntryNote(id, note);
    await _reload();
  }

  Future<void> deleteEntry(int id) async {
    final repository = ref.read(historyRepositoryProvider);
    await repository.deleteEntry(id);
    await _reload();
  }

  Future<void> clearAll() async {
    final repository = ref.read(historyRepositoryProvider);
    await repository.clearAll();
    await _reload();
  }

  Future<void> _reload() async {
    // Invalidar también las consultas en curso previas al borrado.
    ref.invalidateSelf();
    await future;
  }
}

final historyControllerProvider =
    AsyncNotifierProvider<HistoryController, List<HistoryEntry>>(
      HistoryController.new,
    );
