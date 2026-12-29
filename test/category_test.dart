import 'dart:io';

import 'package:flutter_mydompet/core/database/database_helper.dart';
import 'package:flutter_mydompet/core/models/transaction_type.dart';
import 'package:flutter_mydompet/features/periods/models/period.dart';
import 'package:flutter_mydompet/features/periods/repositories/period_repository.dart';
import 'package:flutter_mydompet/features/transactions/providers/transaction_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  late Directory folder;
  late DatabaseHelper helper;
  late TransactionProvider provider;

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('dompetkos_kategori');
    helper = DatabaseHelper(
      factory: databaseFactoryFfi,
      path: p.join(folder.path, DatabaseHelper.fileName),
    );
    await PeriodRepository(helper).insert(
      Period(
        startDate: DateTime(2026, 12, 29),
        expectedEndDate: DateTime(2027, 1, 29),
        initialBalance: 1500000,
        createdAt: DateTime(2026, 12, 29),
      ),
    );
    provider = TransactionProvider(helper);
    await provider.load();
  });

  tearDown(() async {
    await helper.close();
    await folder.delete(recursive: true);
  });

  Future<int> tambahKategori(String name) async {
    await provider.addCategory(
      name: name,
      color: '#62D99B',
      type: TransactionType.expense,
    );
    return provider.allCategories.firstWhere((c) => c.name == name).id!;
  }

  test('kategori terpakai tidak bisa dihapus', () async {
    final id = await tambahKategori('Laundry');
    await provider.add(
      type: TransactionType.expense,
      amount: 10000,
      categoryId: id,
      date: DateTime(2026, 12, 29),
    );

    expect(provider.categoryUsage(id), 1);
    await expectLater(provider.deleteCategory(id), throwsStateError);

    await provider.delete(provider.transactions.single.id);
    await provider.deleteCategory(id);
    expect(provider.categoryName(id), 'Lainnya');
    expect(provider.allCategories.any((c) => c.id == id), isFalse);
  });

  test('kategori bawaan tidak bisa dihapus', () async {
    final bawaan = provider.allCategories.first;

    await expectLater(provider.deleteCategory(bawaan.id!), throwsStateError);
  });

  test('nama kembar ditolak', () async {
    await tambahKategori('Laundry');

    await expectLater(tambahKategori('laundry'), throwsStateError);
  });

  test('nama pengguna bisa diganti', () async {
    await provider.saveName('  Budi ');

    expect(provider.userName, 'Budi');
  });
}
