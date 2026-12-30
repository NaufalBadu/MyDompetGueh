import '../../../core/database/database_helper.dart';
import '../../../core/database/database_migrations.dart';
import '../../../core/database/database_tables.dart';

/// Mengembalikan database seperti baru dipasang.
class DataResetService {
  DataResetService(this._helper);

  final DatabaseHelper _helper;

  /// Satu transaksi database: semua terhapus atau tidak sama sekali.
  Future<void> wipe() async {
    final db = await _helper.database;
    await db.transaction((txn) async {
      // Tabel yang merujuk tabel lain dihapus lebih dulu.
      for (final table in [
        Tables.savingsGoals,
        Tables.debts,
        Tables.transactions,
        Tables.bills,
        Tables.categories,
        Tables.periods,
        Tables.users,
      ]) {
        await txn.delete(table);
      }
      await DatabaseMigrations.seedCategories(txn);
    });
  }
}
