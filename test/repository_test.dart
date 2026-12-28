import 'dart:io';

import 'package:flutter_mydompet/core/database/database_helper.dart';
import 'package:flutter_mydompet/core/models/transaction_type.dart';
import 'package:flutter_mydompet/features/bills/models/bill.dart';
import 'package:flutter_mydompet/features/bills/repositories/bill_repository.dart';
import 'package:flutter_mydompet/features/onboarding/repositories/user_repository.dart';
import 'package:flutter_mydompet/features/periods/models/period.dart';
import 'package:flutter_mydompet/features/periods/repositories/period_repository.dart';
import 'package:flutter_mydompet/features/transactions/models/transaction_model.dart';
import 'package:flutter_mydompet/features/transactions/repositories/category_repository.dart';
import 'package:flutter_mydompet/features/transactions/repositories/transaction_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Directory folder;
  late DatabaseHelper helper;
  late TransactionRepository transaksi;
  late BillRepository tagihan;
  late int periodeId;

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('dompetkos_repo');
    helper = DatabaseHelper(
      factory: databaseFactoryFfi,
      path: p.join(folder.path, DatabaseHelper.fileName),
    );
    transaksi = TransactionRepository(helper);
    tagihan = BillRepository(helper);
    periodeId = await PeriodRepository(helper).insert(
      Period(
        startDate: DateTime(2026, 12, 8),
        expectedEndDate: DateTime(2027, 1, 8),
        initialBalance: 1500000,
        createdAt: DateTime(2026, 12, 8),
      ),
    );
  });

  tearDown(() async {
    await helper.close();
    await folder.delete(recursive: true);
  });

  TransactionModel pengeluaran({int? billId}) => TransactionModel(
        id: 'trx-1',
        periodId: periodeId,
        categoryId: 1,
        billId: billId,
        type: TransactionType.expense,
        amount: 25000,
        date: DateTime(2026, 12, 28),
        createdAt: DateTime(2026, 12, 28),
        updatedAt: DateTime(2026, 12, 28),
      );

  test('nama pengguna disimpan lalu diganti, tetap satu pengguna', () async {
    final repo = UserRepository(helper);
    await repo.saveName('Naufal');
    final pertama = await repo.get();
    await repo.saveName('Badu');
    final kedua = await repo.get();

    expect(kedua?.name, 'Badu');
    expect(kedua?.id, pertama?.id);
  });

  test('periode aktif dan kategori terbaca', () async {
    final periode = await PeriodRepository(helper).getActive();
    final kategori = await CategoryRepository(helper)
        .getByType(TransactionType.income);

    expect(periode?.initialBalance, 1500000);
    expect(periode?.expectedEndDate, DateTime(2027, 1, 8));
    expect(kategori, hasLength(3));
  });

  test('tambah, ubah, hapus transaksi mengubah total', () async {
    Future<int> total() =>
        transaksi.total(periodeId, TransactionType.expense);

    await transaksi.insert(pengeluaran());
    expect(await total(), 25000);

    await transaksi.update(pengeluaran().copyWith(amount: 40000));
    expect(await total(), 40000);

    await transaksi.delete('trx-1');
    expect(await total(), 0);
  });

  test('menghapus pembayaran membuat tagihan belum dibayar lagi', () async {
    final billId = await tagihan.insert(
      Bill(
        periodId: periodeId,
        name: 'Kos',
        amount: 500000,
        dueDate: DateTime(2027, 1, 5),
        status: BillStatus.paid,
        paidAt: DateTime(2026, 12, 28),
      ),
    );
    await transaksi.insert(pengeluaran(billId: billId));
    expect(await tagihan.unpaidTotal(periodeId), 0);

    await transaksi.delete('trx-1');

    expect(await tagihan.unpaidTotal(periodeId), 500000);
    expect((await tagihan.getByPeriod(periodeId)).single.paidAt, isNull);
  });
}
