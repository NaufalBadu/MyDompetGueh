import 'dart:convert';
import 'dart:io';

import 'package:flutter_mydompet/core/database/database_helper.dart';
import 'package:flutter_mydompet/core/models/transaction_type.dart';
import 'package:flutter_mydompet/features/bills/providers/bill_provider.dart';
import 'package:flutter_mydompet/features/periods/models/period.dart';
import 'package:flutter_mydompet/features/periods/repositories/period_repository.dart';
import 'package:flutter_mydompet/features/settings/services/backup_service.dart';
import 'package:flutter_mydompet/features/transactions/providers/transaction_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  late Directory folder;
  late DatabaseHelper helper;
  late TransactionProvider provider;
  late BackupService service;
  final now = DateTime(2026, 12, 29, 10);

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('dompetkos_backup');
    helper = DatabaseHelper(
      factory: databaseFactoryFfi,
      path: p.join(folder.path, DatabaseHelper.fileName),
    );
    await PeriodRepository(helper).insert(
      Period(
        startDate: DateTime(2026, 12, 29),
        expectedEndDate: DateTime(2027, 1, 29),
        initialBalance: 1500000,
        createdAt: now,
      ),
    );
    provider = TransactionProvider(helper);
    service = BackupService(helper);
    await provider.saveName('Budi');

    // Satu tagihan lunas supaya relasi antar tabel ikut diuji.
    final bills = BillProvider(helper);
    await bills.load();
    await bills.add(name: 'Kos', amount: 500000, dueDate: DateTime(2027, 1, 5));
    await bills.pay(bills.bills.single);
    await provider.load();
  });

  tearDown(() async {
    await helper.close();
    await folder.delete(recursive: true);
  });

  test('data kembali utuh setelah dipulihkan', () async {
    final backup = await service.export(now: now);

    await provider.delete(provider.transactions.single.id);
    await provider.saveName('Lain');
    await provider.addCategory(
      name: 'Laundry',
      color: '#62D99B',
      type: TransactionType.expense,
    );

    await service.restore(service.parse(backup));
    await provider.load();

    expect(await service.export(now: now), backup);
    expect(provider.balance, 1000000);
    expect(provider.userName, 'Budi');
  });

  test('file sembarang ditolak', () {
    for (final text in ['bukan json', '[]', '{"app":"lain"}']) {
      expect(() => service.parse(text), throwsFormatException);
    }
  });

  test('nominal bertipe salah ditolak', () async {
    final root = jsonDecode(await service.export()) as Map<String, dynamic>;
    root['tables']['transactions'][0]['amount'] = 'banyak';

    expect(() => service.parse(jsonEncode(root)), throwsFormatException);
  });

  test('pemulihan yang gagal tidak merusak data lama', () async {
    final before = await service.export(now: now);
    final root = jsonDecode(before) as Map<String, dynamic>;
    // Merujuk kategori yang tidak ada, ditolak database.
    root['tables']['transactions'][0]['category_id'] = 999;

    await expectLater(
      service.restore(service.parse(jsonEncode(root))),
      throwsA(anything),
    );
    expect(await service.export(now: now), before);
  });
}
