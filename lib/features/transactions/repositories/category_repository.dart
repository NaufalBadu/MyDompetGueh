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
    return db.insert(Tables.categories, category.toMap());
  }
}
