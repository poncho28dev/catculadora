import 'dart:async';

import 'package:catculador/core/math_engine/models/math_precision.dart';
import 'package:catculador/features/calculator/presentation/providers/calculator_controller.dart';
import 'package:catculador/features/calculator/presentation/widgets/quick_history_panel.dart';
import 'package:catculador/features/history/data/history_repository_impl.dart';
import 'package:catculador/features/history/domain/entities/history_entry.dart';
import 'package:catculador/features/history/domain/repositories/history_repository.dart';
import 'package:catculador/features/history/presentation/providers/history_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rational/rational.dart';

class _DelayedRepository extends Fake implements HistoryRepository {
  final data = InMemoryHistoryRepository();
  Completer<List<HistoryEntry>>? pending;

  @override
  Future<List<HistoryEntry>> getEntries({
    String query = '',
    int offset = 0,
    int? limit,
  }) =>
      pending?.future ??
      data.getEntries(query: query, offset: offset, limit: limit);

  @override
  Future<HistoryEntry> saveEntry({
    required String expression,
    required String result,
    required String angleUnitCode,
    Rational? exactValue,
    ValueOrigin origin = exactOrigin,
    String? note,
  }) => data.saveEntry(
    expression: expression,
    result: result,
    exactValue: exactValue,
    origin: origin,
    note: note,
    angleUnitCode: angleUnitCode,
  );

  @override
  Future<void> updateEntryNote(int id, String? note) =>
      data.updateEntryNote(id, note);

  @override
  Future<void> clearAll() => data.clearAll();

  @override
  Future<void> deleteEntry(int id) => data.deleteEntry(id);
}

void main() {
  test('las notas cuentan grafemas completos', () {
    for (final emoji in ['🐱', '👩‍👦', '🇪🇸', 'e\u0301']) {
      final value = 'a' * 119 + emoji;
      expect(normalizeHistoryNote('${value}z'), value);
    }
  });
  test('pagina más de 500 entradas y reinicia la búsqueda literal', () async {
    final c = ProviderContainer();
    addTearDown(c.dispose);
    final repo = c.read(historyRepositoryProvider);
    for (var i = 0; i < 503; i++) {
      await repo.saveEntry(
        expression: '$i',
        result: '$i',
        angleUnitCode: 'degrees',
        note: i == 0 ? 'Árbol_10%' : 'otro',
      );
    }
    final ctrl = c.read(historyControllerProvider.notifier);
    expect(await c.read(historyControllerProvider.future), hasLength(50));
    for (var i = 0; i < 10; i++) {
      await Future.wait([ctrl.loadMore(), ctrl.loadMore()]);
    }
    final entries = c.read(historyControllerProvider).requireValue;
    expect(entries.map((e) => e.id).toSet(), hasLength(503));
    expect(entries.last.id, 1);
    expect(ctrl.hasMore, isFalse);
    for (final q in ['%', '_', 'árbol']) {
      c.read(historySearchQueryProvider.notifier).setQuery(q);
      expect((await c.read(historyControllerProvider.future)).single.id, 1);
    }
    await expectLater(repo.updateEntryNote(504, 'x'), throwsStateError);
  });

  for (final all in [false, true]) {
    testWidgets(
      'El panel no recupera datos tras ${all ? "vaciar" : "borrar una entrada"} aunque la lectura se retrase o falle',
      (tester) async {
        final repo = _DelayedRepository();
        final container = ProviderContainer(
          overrides: [historyRepositoryProvider.overrideWithValue(repo)],
        );
        addTearDown(container.dispose);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const MaterialApp(home: Scaffold(body: QuickHistoryPanel())),
          ),
        );
        await tester.pumpAndSettle();
        container.read(calculatorControllerProvider.notifier)
          ..inputDigit('9')
          ..inputOperator('+')
          ..inputDigit('7')
          ..evaluate();
        await tester.pumpAndSettle();
        expect(find.text('9+7'), findsOneWidget);
        final old = await repo.data.getEntries();
        final slow = Completer<List<HistoryEntry>>();
        repo.pending = slow;
        container.read(historySearchQueryProvider.notifier).setQuery('9');
        await tester.pump();
        expect(find.text('9+7'), findsNothing);
        repo.pending = null;
        final ctrl = container.read(historyControllerProvider.notifier);
        if (all) {
          await ctrl.clearAll();
        } else {
          await ctrl.deleteEntry(old.single.id);
        }
        slow.complete(old);
        await tester.pumpAndSettle();
        expect(container.read(historyControllerProvider).requireValue, isEmpty);
        expect(find.text('9+7'), findsNothing);
        repo.pending = Completer<List<HistoryEntry>>();
        container.read(historySearchQueryProvider.notifier).clear();
        await tester.pump();
        repo.pending!.completeError(StateError('lectura fallida'));
        await tester.pumpAndSettle();
        expect(find.text('No se pudo cargar el historial'), findsOneWidget);
        expect(find.text('9+7'), findsNothing);
      },
    );
  }
}
