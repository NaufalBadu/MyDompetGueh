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

  test('sisa hari sampai kiriman berikutnya', () {
    final period = Period(
      startDate: DateTime(2026, 12, 29),
      expectedEndDate: DateTime(2027, 1, 29),
      initialBalance: 1500000,
      createdAt: DateTime(2026, 12, 29),
    );

    expect(period.daysLeft(DateTime(2026, 12, 29, 23, 59)), 31);
    expect(period.daysLeft(DateTime(2027, 1, 28)), 1);
    expect(period.daysLeft(DateTime(2027, 1, 29)), 0);
    expect(period.daysLeft(DateTime(2027, 1, 31)), -2);
  });

  test('saldo berubah sesuai nominal', () async {
    final folder = await Directory.systemTemp.createTemp('dompetkos_saldo');
    final helper = DatabaseHelper(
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
    final provider = TransactionProvider(helper);
    await provider.load();
    expect(provider.balance, 1500000);

    Future<void> tambah(TransactionType type, int amount) async {
      final kategori = await provider.categories(type);
      await provider.add(
        type: type,
        amount: amount,
        categoryId: kategori.first.id!,
        date: DateTime(2026, 12, 29),
      );
    }

    await tambah(TransactionType.expense, 25000);
    expect(provider.balance, 1475000);

    await tambah(TransactionType.income, 100000);
    expect(provider.balance, 1575000);

    final lama = provider.transactions
        .firstWhere((t) => t.type == TransactionType.expense);
    await provider.update(
      lama,
      type: lama.type,
      amount: 40000,
      categoryId: lama.categoryId,
      date: lama.date,
      note: 'makan siang',
    );
    expect(provider.balance, 1560000);
    expect(provider.find(lama.id)!.note, 'makan siang');

    await provider.update(
      provider.find(lama.id)!,
      type: lama.type,
      amount: 40000,
      categoryId: lama.categoryId,
      date: lama.date,
      note: '',
    );
    expect(provider.find(lama.id)!.note, isNull);

    await provider.delete(lama.id);
    expect(provider.balance, 1600000);
    expect(provider.find(lama.id), isNull);

    await helper.close();
    await folder.delete(recursive: true);
  });
}
