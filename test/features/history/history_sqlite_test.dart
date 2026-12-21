import 'dart:ffi';
import 'dart:io';

import 'package:catculador/core/math_engine/math_engine.dart';
import 'package:catculador/features/history/data/history_database.dart';
import 'package:catculador/features/history/data/history_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as path;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:sqlite3/open.dart';

void main() {
  sqfliteFfiInit();
  if (Platform.isLinux) {
    open.overrideFor(
      OperatingSystem.linux,
      () => DynamicLibrary.open('libsqlite3.so.0'),
    );
  }
  databaseFactory = databaseFactoryFfiNoIsolate;
  for (final version in [0, 1, 2, 3, 4]) {
    test(
      'SQLite v$version a v5: migración, búsqueda literal y paginación',
      () async {
        final dir = await Directory.systemTemp.createTemp('cat-history-');
        await databaseFactory.setDatabasesPath(dir.path);
        final history = HistoryDatabase.instance;
        addTearDown(() async {
          await history.close();
          await dir.delete(recursive: true);
        });
        if (version > 0) {
          final previous = await openDatabase(
            path.join(dir.path, 'catculador_history.db'),
            version: version,
            onCreate: (db, v) async {
              await db.execute(
                'CREATE TABLE history_entries (id INTEGER PRIMARY KEY AUTOINCREMENT, expression TEXT, result TEXT, angle_unit TEXT, created_at INTEGER)',
              );
              if (v >= 2) {
                await db.execute(
                  'ALTER TABLE history_entries ADD COLUMN exact_numerator TEXT',
                );
                await db.execute(
                  'ALTER TABLE history_entries ADD COLUMN exact_denominator TEXT',
                );
              }
              if (v >= 3) {
                await db.execute(
                  'ALTER TABLE history_entries ADD COLUMN note TEXT',
                );
              }
              if (v >= 4) {
                await db.execute(
                  'ALTER TABLE history_entries ADD COLUMN note_search TEXT',
                );
              }
              final batch = db.batch();
              for (var i = 0; i < 503; i++) {
                batch.insert('history_entries', {
                  'expression': '1÷3',
                  'result': '0.333',
                  'angle_unit': 'degrees',
                  'created_at': 1,
                  if (v >= 2) ...{
                    'exact_numerator': '1',
                    'exact_denominator': '3',
                  },
                  if (v >= 4) 'note_search': 'árbol_$i',
                  if (v >= 3) 'note': 'Árbol_$i',
                });
              }
              await batch.commit(noResult: true);
            },
          );
          await previous.close();
        }
        final repo = SqliteHistoryRepository(history);
        if (version > 0) {
          final last = await repo.getEntries(offset: 500, limit: 50);
          expect(last.first.origin.precision, MathPrecision.approximate);
          expect(last.map((e) => e.id), [3, 2, 1]);
          expect(
            last.first.exactValue?.denominator,
            version >= 2 ? BigInt.from(3) : null,
          );
          expect(
            (await repo.getEntries(query: 'árbol_502')).length,
            version >= 3 ? 1 : 0,
          );
        }
        final row = await repo.saveEntry(
          expression: '10%',
          result: '0.1',
          angleUnitCode: 'degrees',
          note: 'Gato🐱',
        );
        expect((await repo.getEntries(query: '%')).single.id, row.id);
        await repo.updateEntryNote(row.id, 'Éxito_🐱');
        await history.close();
        expect((await repo.getEntries(query: 'éXITO_🐱')).single.id, row.id);
        expect(await repo.getEntries(query: 'Gato'), isEmpty);
        expect(
          (await repo.getEntries(query: '_')).length,
          version >= 3 ? 504 : 1,
        );
        await repo.deleteEntry(row.id);
        const engine = MathEngineService();
        final root = engine.evaluate('√(2)') as MathSuccess;
        await repo.saveEntry(
          expression: '√(2)',
          result: '1.414',
          angleUnitCode: 'degrees',
          exactValue: root.exactValue,
          origin: root.origin,
        );
        await history.close();
        final saved = (await repo.getEntries()).first;
        expect(saved.origin, root.origin);
        expect(saved.exactValue, root.exactValue);
        await expectLater(repo.updateEntryNote(row.id, 'x'), throwsStateError);
      },
    );
  }
}
