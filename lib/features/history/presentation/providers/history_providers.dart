import 'package:catculador/core/math_engine/models/math_precision.dart';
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

// Un evento por borrado, incluso cuando se eliminan todos los registros.
final historyDeletionProvider = NotifierProvider<HistoryDeletion, ({int? id})?>(
  HistoryDeletion.new,
);

final class HistoryDeletion extends Notifier<({int? id})?> {
  @override
  ({int? id})? build() => null;
  void publish(int? id) => state = (id: id);
}

/// Controlador reactivo del historial persistente con búsqueda instantánea.
final class HistoryController extends AsyncNotifier<List<HistoryEntry>> {
  static const pageSize = 50;
  bool hasMore = false;
  bool _fetching = false;
  int _revision = 0;

  Future<void> loadMore() async {
    final entries = state.asData?.value;
    if (entries == null || !hasMore || _fetching) return;
    _fetching = true;
    final revision = _revision;
    final query = ref.read(historySearchQueryProvider);
    try {
      final next = await ref
          .read(historyRepositoryProvider)
          .getEntries(
            query: query,
            offset: entries.length,
            limit: pageSize + 1,
          );
      if (revision != _revision ||
          query != ref.read(historySearchQueryProvider)) {
        return;
      }
      hasMore = next.length > pageSize;
      state = AsyncData([...entries, ...next.take(pageSize)]);
    } catch (error, stack) {
      if (revision == _revision) state = AsyncError(error, stack);
    } finally {
      if (revision == _revision) _fetching = false;
    }
  }

  @override
  Future<List<HistoryEntry>> build() async {
    final repository = ref.watch(historyRepositoryProvider);
    final query = ref.watch(historySearchQueryProvider);
    final revision = ++_revision;
    ref.onDispose(() {
      _revision++;
    });
    _fetching = false;
    hasMore = false;
    final entries = await repository.getEntries(
      query: query,
      limit: pageSize + 1,
    );
    if (revision == _revision) hasMore = entries.length > pageSize;
    return entries.take(pageSize).toList(growable: false);
  }

  Future<HistoryEntry> addEntry({
    required String expression,
    required String result,
    required AngleUnit angleUnit,
    Rational? exactValue,
    ValueOrigin origin = exactOrigin,
    String? note,
  }) async {
    final repository = ref.read(historyRepositoryProvider);
    final entry = await repository.saveEntry(
      expression: expression,
      result: result,
      exactValue: exactValue,
      origin: origin,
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
    ref.read(historyDeletionProvider.notifier).publish(id);
    await _reload();
  }

  Future<void> clearAll() async {
    final repository = ref.read(historyRepositoryProvider);
    await repository.clearAll();
    ref.read(historyDeletionProvider.notifier).publish(null);
    await _reload();
  }

  Future<void> _reload() async {
    // Invalidar también las consultas en curso previas al borrado.
    _revision++;
    ref.invalidateSelf();
    await future;
  }
}

final historyControllerProvider =
    AsyncNotifierProvider<HistoryController, List<HistoryEntry>>(
      HistoryController.new,
    );
