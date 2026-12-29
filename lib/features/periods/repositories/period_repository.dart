import '../../../core/database/database_helper.dart';
import '../../../core/database/database_tables.dart';
import '../../../core/models/transaction_type.dart';
import '../../bills/models/bill.dart';
import '../models/period.dart';

class PeriodRepository {
  PeriodRepository(this._helper);

  final DatabaseHelper _helper;

  Future<int> insert(Period period) async {
    final db = await _helper.database;
    return db.insert(Tables.periods, period.toMap());
  }

  Future<Period?> getActive() async {
    final db = await _helper.database;
    final rows = await db.query(
      Tables.periods,
      where: 'status = ?',
      whereArgs: [PeriodStatus.active.name],
      limit: 1,
    );
    return rows.isEmpty ? null : Period.fromMap(rows.first);
  }

  /// Menutup periode [oldId] dan membuka yang baru dalam satu transaksi
  /// database. Saldo awal baru = saldo akhir lama + [income]. Kiriman tidak
  /// dicatat lagi sebagai transaksi supaya tidak terhitung dua kali.
  Future<void> startNew(
    int oldId, {
    required DateTime startDate,
    required DateTime endDate,
    required int income,
    int? expectedIncome,
    required DateTime createdAt,
  }) async {
    final db = await _helper.database;
    await db.transaction((txn) async {
      final rows = await txn.query(
        Tables.periods,
        where: 'id = ? AND status = ?',
        whereArgs: [oldId, PeriodStatus.active.name],
      );
      if (rows.isEmpty) throw StateError('Periode sudah ditutup');

      final sum = await txn.rawQuery(
        'SELECT COALESCE(SUM(CASE WHEN type = ? THEN amount ELSE -amount END), '
        '0) AS total FROM ${Tables.transactions} WHERE period_id = ?',
        [TransactionType.income.name, oldId],
      );
      final balance =
          Period.fromMap(rows.first).initialBalance + (sum.first['total'] as int);

      // Ditutup dulu karena hanya boleh ada satu periode aktif.
      await txn.update(
        Tables.periods,
        {'status': PeriodStatus.completed.name},
        where: 'id = ?',
        whereArgs: [oldId],
      );
      final newId = await txn.insert(
        Tables.periods,
        Period(
          startDate: startDate,
          expectedEndDate: endDate,
          initialBalance: balance + income,
          expectedIncome: expectedIncome,
          createdAt: createdAt,
        ).toMap(),
      );
      await txn.update(
        Tables.bills,
        {'period_id': newId},
        where: 'period_id = ? AND status = ?',
        whereArgs: [oldId, BillStatus.unpaid.name],
      );
    });
  }

  /// Terbaru lebih dulu.
  Future<List<Period>> getAll() async {
    final db = await _helper.database;
    final rows = await db.query(Tables.periods, orderBy: 'start_date DESC, id DESC');
    return rows.map(Period.fromMap).toList();
  }
}
