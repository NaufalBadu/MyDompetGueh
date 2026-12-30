import '../../../core/database/database_helper.dart';
import '../../../core/database/database_tables.dart';
import '../models/debt.dart';

class DebtRepository {
  DebtRepository(this._helper);

  final DatabaseHelper _helper;

  /// Belum lunas lebih dulu, lalu yang terbaru.
  Future<List<Debt>> getAll() async {
    final db = await _helper.database;
    final rows = await db.query(
      Tables.debts,
      orderBy: 'paid_at IS NOT NULL, date DESC, id DESC',
    );
    return rows.map(Debt.fromMap).toList();
  }

  /// Patungan menambah beberapa baris sekaligus, semua atau tidak sama sekali.
  Future<void> insertAll(List<Debt> debts) async {
    final db = await _helper.database;
    await db.transaction((txn) async {
      for (final debt in debts) {
        await txn.insert(Tables.debts, debt.toMap());
      }
    });
  }

  /// Null mengembalikan ke belum lunas.
  Future<void> setPaid(int id, DateTime? paidAt) async {
    final db = await _helper.database;
    await db.update(
      Tables.debts,
      {'paid_at': paidAt?.toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> delete(int id) async {
    final db = await _helper.database;
    await db.delete(Tables.debts, where: 'id = ?', whereArgs: [id]);
  }
}
