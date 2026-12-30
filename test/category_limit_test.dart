import 'dart:io';

import 'package:flutter_mydompet/core/database/database_helper.dart';
import 'package:flutter_mydompet/core/database/database_migrations.dart';
import 'package:flutter_mydompet/core/database/database_tables.dart';
import 'package:flutter_mydompet/core/models/transaction_type.dart';
import 'package:flutter_mydompet/features/transactions/models/category_model.dart';
import 'package:flutter_mydompet/features/transactions/repositories/category_repository.dart';
import 'package:flutter_mydompet/features/transactions/services/category_limit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

CategoryLimit limit(int spent) => CategoryLimit(
      category: const CategoryModel(
        id: 1,
        name: 'Hiburan',
        icon: 'movie',
        color: '#F28FB0',
        type: TransactionType.expense,
      ),
      limit: 100000,
      spent: spent,
    );

void main() {
  setUpAll(sqfliteFfiInit);

  test('peringatan mulai 80 persen', () {
    expect(limit(79999).needsWarning, isFalse);
    expect(limit(80000).isNear, isTrue);
    expect(limit(100000).isOver, isFalse);
    expect(limit(100000).message, 'Batas Hiburan sudah habis.');
    expect(limit(100001).isOver, isTrue);
  });

  test('database versi 1 naik ke versi 2 tanpa kehilangan data', () async {
    final folder = await Directory.systemTemp.createTemp('dompetkos_migrasi');
    final path = p.join(folder.path, DatabaseHelper.fileName);

    final old = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 1,
        onCreate: (db, version) => DatabaseMigrations.migrate(db, 0, 1),
      ),
    );
    await old.insert(Tables.users, {'name': 'Budi', 'created_at': '2026-12-30'});
    await old.close();

    final helper = DatabaseHelper(factory: databaseFactoryFfi, path: path);
    final repository = CategoryRepository(helper);
    var first = (await repository.getByType(TransactionType.expense)).first;
    expect(first.budgetLimit, isNull);

    await repository.setLimit(first.id!, 200000);
    first = (await repository.getByType(TransactionType.expense)).first;
    expect(first.budgetLimit, 200000);

    await repository.setLimit(first.id!, null);
    first = (await repository.getByType(TransactionType.expense)).first;
    expect(first.budgetLimit, isNull);

    final db = await helper.database;
    expect((await db.query(Tables.users)).single['name'], 'Budi');
    await helper.close();
    await folder.delete(recursive: true);
  });
}
