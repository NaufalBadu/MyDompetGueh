import 'package:sqflite/sqflite.dart';

import '../../../core/database/database_helper.dart';
import '../../../core/database/database_tables.dart';
import '../../../core/models/transaction_type.dart';
import '../models/category_model.dart';

class CategoryRepository {
  CategoryRepository(this._helper);

  final DatabaseHelper _helper;

  Future<List<CategoryModel>> getByType(TransactionType type) async {
    final db = await _helper.database;
    final rows = await db.query(
      Tables.categories,
      where: 'type = ?',
      whereArgs: [type.name],
      orderBy: 'id',
    );
    return rows.map(CategoryModel.fromMap).toList();
  }

  Future<int> insert(CategoryModel category) async {
    final db = await _helper.database;
    return db.transaction((txn) async {
      await _ensureUniqueName(txn, category);
      return txn.insert(Tables.categories, category.toMap());
    });
  }

  /// Hanya nama dan warna. Jenis tidak bisa diganti, dan kategori bawaan
  /// tidak bisa diubah.
  Future<void> update(CategoryModel category) async {
    final db = await _helper.database;
    await db.transaction((txn) async {
      await _ensureUniqueName(txn, category);
      await txn.update(
        Tables.categories,
        {'name': category.name, 'color': category.color},
        where: 'id = ? AND is_default = 0',
        whereArgs: [category.id],
      );
    });
  }

  /// Null menghapus batas. Kategori bawaan juga boleh dibatasi.
  Future<void> setLimit(int id, int? limit) async {
    final db = await _helper.database;
    await db.update(
      Tables.categories,
      {'budget_limit': limit},
      where: 'id = ? AND type = ?',
      whereArgs: [id, TransactionType.expense.name],
    );
  }

  /// Ditolak kalau kategori bawaan atau sudah dipakai transaksi.
  Future<void> delete(int id) async {
    final db = await _helper.database;
    await db.transaction((txn) async {
      final used = await txn.query(
        Tables.transactions,
        columns: ['id'],
        where: 'category_id = ?',
        whereArgs: [id],
        limit: 1,
      );
      if (used.isNotEmpty) throw StateError('Kategori masih dipakai');

      final deleted = await txn.delete(
        Tables.categories,
        where: 'id = ? AND is_default = 0',
        whereArgs: [id],
      );
      if (deleted == 0) throw StateError('Kategori bawaan tidak bisa dihapus');
    });
  }

  /// Nama tidak boleh kembar dalam satu jenis, huruf besar kecil diabaikan.
  Future<void> _ensureUniqueName(
    DatabaseExecutor db,
    CategoryModel category,
  ) async {
    final rows = await db.query(
      Tables.categories,
      columns: ['id'],
      where: 'LOWER(name) = LOWER(?) AND type = ?',
      whereArgs: [category.name, category.type.name],
    );
    if (rows.any((row) => row['id'] != category.id)) {
      throw StateError('Nama kategori sudah ada');
    }
  }
}
