import '../../../core/database/database_helper.dart';
import '../../../core/database/database_tables.dart';
import '../../../core/models/transaction_type.dart';
import '../../transactions/models/transaction_model.dart';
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

  /// Mencatat pengeluaran dan menandai lunas dalam satu transaksi database,
  /// jadi keduanya berhasil atau keduanya batal.
  Future<void> pay(
    int billId, {
    required String transactionId,
    required DateTime paidAt,
  }) async {
    final db = await _helper.database;
    await db.transaction((txn) async {
      final rows = await txn.query(
        Tables.bills,
        where: 'id = ? AND status = ?',
        whereArgs: [billId, BillStatus.unpaid.name],
      );
      if (rows.isEmpty) throw StateError('Tagihan sudah dibayar atau dihapus');
      final bill = Bill.fromMap(rows.first);

      final categories = await txn.query(
        Tables.categories,
        columns: ['id'],
        where: 'name = ? AND type = ?',
        whereArgs: ['Tagihan', TransactionType.expense.name],
        limit: 1,
      );

      await txn.insert(
        Tables.transactions,
        TransactionModel(
          id: transactionId,
          periodId: bill.periodId,
          categoryId: categories.single['id'] as int,
          billId: billId,
          type: TransactionType.expense,
          amount: bill.amount,
          date: paidAt,
          note: bill.name,
          createdAt: paidAt,
          updatedAt: paidAt,
        ).toMap(),
      );
      await txn.update(
        Tables.bills,
        {'status': BillStatus.paid.name, 'paid_at': paidAt.toIso8601String()},
        where: 'id = ?',
        whereArgs: [billId],
      );
    });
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
