import '../../../core/database/database_helper.dart';
import '../../../core/database/database_tables.dart';
import '../models/app_user.dart';

/// Aplikasi ini hanya punya satu pengguna.
class UserRepository {
  UserRepository(this._helper);

  final DatabaseHelper _helper;

  Future<AppUser?> get() async {
    final db = await _helper.database;
    final rows = await db.query(Tables.users, limit: 1);
    return rows.isEmpty ? null : AppUser.fromMap(rows.first);
  }

  /// Menyimpan nama baru atau mengganti nama yang sudah ada.
  Future<void> saveName(String name) async {
    final db = await _helper.database;
    final current = await get();

    if (current == null) {
      final user = AppUser(name: name, createdAt: DateTime.now());
      await db.insert(Tables.users, user.toMap());
    } else {
      await db.update(
        Tables.users,
        {'name': name},
        where: 'id = ?',
        whereArgs: [current.id],
      );
    }
  }
}
