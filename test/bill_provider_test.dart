import 'dart:io';

import 'package:flutter_mydompet/core/database/database_helper.dart';
import 'package:flutter_mydompet/features/bills/models/bill.dart';
import 'package:flutter_mydompet/features/bills/providers/bill_provider.dart';
import 'package:flutter_mydompet/features/periods/models/period.dart';
import 'package:flutter_mydompet/features/periods/repositories/period_repository.dart';
import 'package:flutter_mydompet/features/transactions/providers/transaction_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  test('tambah, ubah, hapus tagihan dan urut jatuh tempo', () async {
    final folder = await Directory.systemTemp.createTemp('dompetkos_bill');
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
    final provider = BillProvider(helper);
    await provider.load();

    await provider.add(
      name: 'Kos',
      amount: 500000,
      dueDate: DateTime(2027, 1, 10),
    );
    await provider.add(
      name: ' Listrik ',
      amount: 75000,
      dueDate: DateTime(2027, 1, 5),
    );
    expect(provider.bills.map((b) => b.name), ['Listrik', 'Kos']);

    await provider.update(
      provider.bills.first,
      name: 'Listrik',
      amount: 80000,
      dueDate: DateTime(2027, 1, 20),
    );
    expect(provider.bills.map((b) => b.name), ['Kos', 'Listrik']);
    expect(provider.bills.last.amount, 80000);

    await provider.delete(provider.bills.first.id!);
    expect(provider.bills.single.name, 'Listrik');

    await helper.close();
    await folder.delete(recursive: true);
  });

  test('bayar tagihan: sekali bayar satu transaksi, gagal berarti batal',
      () async {
    final folder = await Directory.systemTemp.createTemp('dompetkos_pay');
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
    final bills = BillProvider(helper);
    final transactions = TransactionProvider(helper);
    await bills.load();
    await bills.add(
      name: 'Kos',
      amount: 500000,
      dueDate: DateTime(2027, 1, 10),
    );
    final bill = bills.bills.single;

    // Paksa update status gagal: transaksinya harus ikut batal.
    final db = await helper.database;
    await db.execute(
      'CREATE TRIGGER gagal BEFORE UPDATE ON bills '
      "BEGIN SELECT RAISE(ABORT, 'gagal'); END",
    );
    await expectLater(bills.pay(bill), throwsA(anything));
    await transactions.load();
    expect(transactions.transactions, isEmpty);
    await db.execute('DROP TRIGGER gagal');

    await bills.pay(bill);
    await expectLater(bills.pay(bill), throwsStateError);
    await transactions.load();
    expect(transactions.transactions, hasLength(1));
    expect(transactions.balance, 1000000);
    expect(bills.bills.single.status, BillStatus.paid);

    await transactions.delete(transactions.transactions.single.id);
    await bills.load();
    expect(transactions.balance, 1500000);
    expect(bills.bills.single.status, BillStatus.unpaid);

    await helper.close();
    await folder.delete(recursive: true);
  });
}
