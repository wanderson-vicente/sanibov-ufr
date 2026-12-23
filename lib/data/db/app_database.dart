import 'package:path/path.dart' as p;
import 'package:sqflite_sqlcipher/sqflite.dart';

import '../../core/constants.dart';
import '../../core/date_utils.dart';
import 'key_provider.dart';
import 'migrations/migration_001_init.dart';

class AppDatabase {
  AppDatabase._(this._db);

  final Database _db;
  Database get raw => _db;

  /// Opens the encrypted SQLCipher database on Android/iOS using a random key
  /// stored in the OS keystore/keychain.
  static Future<AppDatabase> openEncrypted({KeyProvider? keyProvider}) async {
    final provider = keyProvider ?? SecureStorageKeyProvider();
    final password = await provider.getOrCreateDatabaseKey();
    final dbDir = await getDatabasesPath();
    final dbPath = p.join(dbDir, AppConstants.dbFileName);

    final db = await openDatabase(
      dbPath,
      password: password,
      version: 1,
      onConfigure: (database) async {
        await database.execute('PRAGMA foreign_keys = ON;');
      },
      onCreate: (database, version) async {
        await runMigrations(database);
      },
      onUpgrade: (database, oldVersion, newVersion) async {
        await runMigrations(database);
      },
      onOpen: (database) async {
        await database.execute('PRAGMA foreign_keys = ON;');
        await runMigrations(database);
      },
    );

    return AppDatabase._(db);
  }

  /// Wraps an already-opened database (e.g., `sqflite_common_ffi` in Linux tests).
  static Future<AppDatabase> fromDatabase(Database db) async {
    await db.execute('PRAGMA foreign_keys = ON;');
    await runMigrations(db);
    return AppDatabase._(db);
  }

  static Future<void> runMigrations(Database db) async {
    await db.execute('''
CREATE TABLE IF NOT EXISTS schema_migrations (
  version INTEGER PRIMARY KEY,
  applied_at TEXT NOT NULL
)
''');

    final rows = await db.query('schema_migrations', columns: ['version']);
    final applied = rows.map((r) => r['version'] as int).toSet();

    if (!applied.contains(1)) {
      await db.transaction((txn) async {
        for (final statement in migration001Statements) {
          await txn.execute(statement);
        }
        await txn.insert(
          'schema_migrations',
          {
            'version': 1,
            'applied_at': AppDateUtils.nowUtcIso(),
          },
          conflictAlgorithm: ConflictAlgorithm.ignore,
        );
      });
    }
  }

  Future<void> close() async {
    await _db.close();
  }
}
