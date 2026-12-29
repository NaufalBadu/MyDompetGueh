import 'package:sqflite/sqflite.dart';

import '../../../core/database/database_helper.dart';
import '../../../core/database/database_tables.dart';
import '../../../core/models/transaction_type.dart';
import '../../periods/models/period.dart';
import '../models/transaction_model.dart';

class TransactionRepository {
  TransactionRepository(this._helper);

  final DatabaseHelper _helper;

  Future<void> insert(TransactionModel transaction) async {
    final db = await _helper.database;
    await db.insert(Tables.transactions, transaction.toMap());
  }

  Future<void> update(TransactionModel transaction) async {
    final db = await _helper.database;
    await db.transaction((txn) async {
      await _ensureOpen(txn, transaction.id);
      await txn.update(
        Tables.transactions,
        transaction.toMap(),
        where: 'id = ?',
        whereArgs: [transaction.id],
      );
    });
  }

  /// Data periode yang sudah ditutup tidak boleh berubah.
  Future<void> _ensureOpen(DatabaseExecutor db, String id) async {
    final rows = await db.rawQuery(
      'SELECT p.status FROM ${Tables.transactions} t '
      'JOIN ${Tables.periods} p ON p.id = t.period_id WHERE t.id = ?',
      [id],
    );
    if (rows.isNotEmpty &&
        rows.first['status'] == PeriodStatus.completed.name) {
      throw StateError('Periode sudah ditutup');
    }
  }

  /// Kalau yang dihapus pembayaran tagihan, tagihannya kembali belum dibayar.
  Future<void> delete(String id) async {
    final db = await _helper.database;
    await db.transaction((txn) async {
      await _ensureOpen(txn, id);
      final rows = await txn.query(
        Tables.transactions,
        columns: ['bill_id'],
        where: 'id = ?',
        whereArgs: [id],
      );
      if (rows.isEmpty) return;

      await txn.delete(Tables.transactions, where: 'id = ?', whereArgs: [id]);

      final billId = rows.first['bill_id'] as int?;
      if (billId != null) {
        await txn.update(
          Tables.bills,
          {'status': 'unpaid', 'paid_at': null},
          where: 'id = ?',
          whereArgs: [billId],
        );
      }
    });
  }

  /// Terbaru lebih dulu.
  Future<List<TransactionModel>> getByPeriod(int periodId) async {
    final db = await _helper.database;
    final rows = await db.query(
      Tables.transactions,
      where: 'period_id = ?',
      whereArgs: [periodId],
      orderBy: 'date DESC, created_at DESC',
    );
    return rows.map(TransactionModel.fromMap).toList();
  }

  /// Semua periode, terbaru lebih dulu.
  Future<List<TransactionModel>> getAll() async {
    final db = await _helper.database;
    final rows = await db.query(
      Tables.transactions,
      orderBy: 'date DESC, created_at DESC',
    );
    return rows.map(TransactionModel.fromMap).toList();
  }

  Future<int> total(int periodId, TransactionType type) async {
    final db = await _helper.database;
    final rows = await db.rawQuery(
      'SELECT COALESCE(SUM(amount), 0) AS total FROM ${Tables.transactions} '
      'WHERE period_id = ? AND type = ?',
      [periodId, type.name],
    );
    return rows.first['total'] as int;
  }
}
