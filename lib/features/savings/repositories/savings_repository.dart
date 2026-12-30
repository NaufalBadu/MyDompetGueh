import '../../../core/database/database_helper.dart';
import '../../../core/database/database_tables.dart';
import '../models/savings_goal.dart';

class SavingsRepository {
  SavingsRepository(this._helper);

  final DatabaseHelper _helper;

  Future<List<SavingsGoal>> getAll() async {
    final db = await _helper.database;
    final rows = await db.query(Tables.savingsGoals, orderBy: 'id');
    return rows.map(SavingsGoal.fromMap).toList();
  }

  Future<void> insert(SavingsGoal goal) async {
    final db = await _helper.database;
    await db.insert(Tables.savingsGoals, goal.toMap());
  }

  /// Nama, nominal target, dan tanggal. Uang terkumpul tidak diubah.
  Future<void> update(SavingsGoal goal) async {
    final db = await _helper.database;
    await db.update(
      Tables.savingsGoals,
      goal.toMap()..remove('saved_amount'),
      where: 'id = ?',
      whereArgs: [goal.id],
    );
  }

  /// [amount] positif menabung, negatif mengambil. Ditolak kalau hasilnya
  /// di bawah nol.
  Future<void> addSaved(int id, int amount) async {
    final db = await _helper.database;
    final changed = await db.rawUpdate(
      'UPDATE ${Tables.savingsGoals} SET saved_amount = saved_amount + ? '
      'WHERE id = ? AND saved_amount + ? >= 0',
      [amount, id, amount],
    );
    if (changed == 0) throw StateError('Tabungan tidak cukup');
  }

  Future<void> delete(int id) async {
    final db = await _helper.database;
    await db.delete(Tables.savingsGoals, where: 'id = ?', whereArgs: [id]);
  }
}
