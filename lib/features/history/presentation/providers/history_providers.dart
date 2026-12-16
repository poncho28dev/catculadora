import 'package:flutter_riverpod/flutter_riverpod.dart';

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

  Future<void> addEntry({
    required String expression,
    required String result,
    required AngleUnit angleUnit,
  }) async {
    final repository = ref.read(historyRepositoryProvider);
    await repository.saveEntry(
      expression: expression,
      result: result,
      angleUnitCode: angleUnit.name,
    );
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
    state = const AsyncData(<HistoryEntry>[]);
  }

  Future<void> _reload() async {
    final repository = ref.read(historyRepositoryProvider);
    final query = ref.read(historySearchQueryProvider);
    final entries = await repository.getEntries(query: query);
    state = AsyncData(entries);
  }
}

final historyControllerProvider =
    AsyncNotifierProvider<HistoryController, List<HistoryEntry>>(
      HistoryController.new,
    );
