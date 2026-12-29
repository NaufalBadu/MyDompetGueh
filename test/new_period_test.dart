import 'dart:io';

import 'package:flutter_mydompet/core/database/database_helper.dart';
import 'package:flutter_mydompet/core/models/transaction_type.dart';
import 'package:flutter_mydompet/features/bills/providers/bill_provider.dart';
import 'package:flutter_mydompet/features/periods/models/period.dart';
import 'package:flutter_mydompet/features/periods/models/period_summary.dart';
import 'package:flutter_mydompet/features/periods/repositories/period_repository.dart';
import 'package:flutter_mydompet/features/transactions/providers/transaction_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  test('periode baru membawa saldo dan tagihan belum dibayar', () async {
    final folder = await Directory.systemTemp.createTemp('dompetkos_period');
    final helper = DatabaseHelper(
      factory: databaseFactoryFfi,
      path: p.join(folder.path, DatabaseHelper.fileName),
    );
    final periods = PeriodRepository(helper);
    await periods.insert(
      Period(
        startDate: DateTime(2026, 11, 29),
        expectedEndDate: DateTime(2026, 12, 29),
        initialBalance: 1500000,
        createdAt: DateTime(2026, 11, 29),
      ),
    );
    final transactions = TransactionProvider(helper);
    final bills = BillProvider(helper);
    await transactions.load();
    await bills.load();
    final oldId = transactions.period!.id!;

    final kategori = await transactions.categories(TransactionType.expense);
    await transactions.add(
      type: TransactionType.expense,
      amount: 200000,
      categoryId: kategori.first.id!,
      date: DateTime(2026, 12, 1),
    );
    await bills.add(
      name: 'Kos',
      amount: 500000,
      dueDate: DateTime(2027, 1, 5),
    );
    await bills.add(
      name: 'Listrik',
      amount: 100000,
      dueDate: DateTime(2026, 12, 10),
    );
    await bills.pay(bills.bills.first);
    await transactions.load();
    expect(transactions.balance, 1200000);

    await transactions.startNewPeriod(
      income: 1000000,
      endDate: DateTime(2027, 1, 29),
      today: DateTime(2026, 12, 29),
    );
    await bills.load();

    expect(transactions.balance, 2200000);
    expect(transactions.transactions, isEmpty);
    expect(transactions.allTransactions, hasLength(2));
    expect(transactions.periods, hasLength(2));
    expect(bills.bills.single.name, 'Kos');

    // Periode yang sama tidak bisa ditutup dua kali.
    await expectLater(
      periods.startNew(
        oldId,
        startDate: DateTime(2026, 12, 29),
        endDate: DateTime(2027, 1, 29),
        income: 1000000,
        createdAt: DateTime(2026, 12, 29),
      ),
      throwsStateError,
    );
    expect(await periods.getAll(), hasLength(2));

    // Data periode lama tetap sama dan tidak bisa diubah.
    final lama = PeriodSummary(
      transactions.periods.firstWhere((p) => p.id == oldId),
      transactions.allTransactions,
    );
    expect(lama.expense, 300000);
    expect(lama.finalBalance, 1200000);
    final trx = lama.transactions.first;
    await expectLater(transactions.delete(trx.id), throwsStateError);
    await expectLater(
      transactions.update(
        trx,
        type: trx.type,
        amount: 1,
        categoryId: trx.categoryId,
        date: trx.date,
      ),
      throwsStateError,
    );
    await transactions.load();
    expect(transactions.allTransactions, hasLength(2));
    expect(transactions.balance, 2200000);

    await helper.close();
    await folder.delete(recursive: true);
  });
}
