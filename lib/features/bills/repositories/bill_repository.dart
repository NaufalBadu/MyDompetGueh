import '../../../core/database/database_helper.dart';
import '../../../core/database/database_tables.dart';
import '../models/bill.dart';

class BillRepository {
  BillRepository(this._helper);

  final DatabaseHelper _helper;

  Future<int> insert(Bill bill) async {
    final db = await _helper.database;
    return db.insert(Tables.bills, bill.toMap());
  }

  Future<void> update(Bill bill) async {
    final db = await _helper.database;
    await db.update(
      Tables.bills,
      bill.toMap(),
      where: 'id = ?',
      whereArgs: [bill.id],
    );
  }

  /// Ditolak database kalau tagihan sudah punya transaksi pembayaran.
  Future<void> delete(int id) async {
    final db = await _helper.database;
    await db.delete(Tables.bills, where: 'id = ?', whereArgs: [id]);
  }

  /// Jatuh tempo terdekat lebih dulu.
  Future<List<Bill>> getByPeriod(int periodId) async {
    final db = await _helper.database;
    final rows = await db.query(
      Tables.bills,
      where: 'period_id = ?',
      whereArgs: [periodId],
      orderBy: 'due_date',
    );
    return rows.map(Bill.fromMap).toList();
  }

  Future<int> unpaidTotal(int periodId) async {
    final db = await _helper.database;
    final rows = await db.rawQuery(
      'SELECT COALESCE(SUM(amount), 0) AS total FROM ${Tables.bills} '
      'WHERE period_id = ? AND status = ?',
      [periodId, BillStatus.unpaid.name],
    );
    return rows.first['total'] as int;
  }
}
