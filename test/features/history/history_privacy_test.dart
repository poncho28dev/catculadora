import 'dart:async';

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
  Future<List<HistoryEntry>> getEntries({String query = ''}) =>
      pending?.future ?? data.getEntries(query: query);

  @override
  Future<HistoryEntry> saveEntry({
    required String expression,
    required String result,
    required String angleUnitCode,
    Rational? exactValue,
    String? note,
  }) => data.saveEntry(
    expression: expression,
    result: result,
    exactValue: exactValue,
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
