import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Base de datos SQLite 100 % local y offline para el historial de cálculos.
final class HistoryDatabase {
  HistoryDatabase._();

  static final HistoryDatabase instance = HistoryDatabase._();

  static const String tableName = 'history_entries';
  static const String _dbFileName = 'catculador_history.db';
  static const int _dbVersion = 3;

  Database? _database;

  Future<Database> get database async {
    final existing = _database;
    if (existing != null && existing.isOpen) {
      return existing;
    }

    final dbDir = await getDatabasesPath();
    final dbPath = p.join(dbDir, _dbFileName);

    _database = await openDatabase(
      dbPath,
      version: _dbVersion,
      onUpgrade: (db, oldVersion, _) async {
        if (oldVersion < 2) {
          await db.execute(
            'ALTER TABLE $tableName ADD COLUMN exact_numerator TEXT',
          );
          await db.execute(
            'ALTER TABLE $tableName ADD COLUMN exact_denominator TEXT',
          );
        }
        if (oldVersion < 3) {
          await db.execute('ALTER TABLE $tableName ADD COLUMN note TEXT');
        }
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $tableName (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            expression TEXT NOT NULL,
            result TEXT NOT NULL,
            exact_numerator TEXT, exact_denominator TEXT,
            note TEXT,
            angle_unit TEXT NOT NULL,
            created_at INTEGER NOT NULL
          )
        ''');
        await db.execute('''
          CREATE INDEX idx_history_created_at
          ON $tableName (created_at DESC)
        ''');
      },
    );
    return _database!;
  }

  Future<void> close() async {
    await _database?.close();
    _database = null;
  }
}
