import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'database_migrations.dart';

/// Membuka database sekali lalu dipakai bersama.
class DatabaseHelper {
  /// [factory] dan [path] hanya diisi saat testing.
  DatabaseHelper({DatabaseFactory? factory, String? path})
      : _factory = factory,
        _path = path;

  static final instance = DatabaseHelper();
  static const fileName = 'dompetkos.db';

  final DatabaseFactory? _factory;
  final String? _path;
  Future<Database>? _database;

  Future<Database> get database => _database ??= _open();

  Future<Database> _open() async {
    final factory = _factory ?? databaseFactory;
    final path = _path ?? p.join(await factory.getDatabasesPath(), fileName);

    return factory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: DatabaseMigrations.latestVersion,
        onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
        onCreate: (db, version) => DatabaseMigrations.migrate(db, 0, version),
        onUpgrade: DatabaseMigrations.migrate,
      ),
    );
  }

  Future<void> close() async {
    final db = await _database;
    _database = null;
    await db?.close();
  }
}
