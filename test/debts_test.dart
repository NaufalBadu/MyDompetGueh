import 'dart:convert';
import 'dart:io';

import 'package:flutter_mydompet/core/database/database_helper.dart';
import 'package:flutter_mydompet/features/debts/models/debt.dart';
import 'package:flutter_mydompet/features/debts/repositories/debt_repository.dart';
import 'package:flutter_mydompet/features/debts/services/split_bill.dart';
import 'package:flutter_mydompet/features/periods/models/period.dart';
import 'package:flutter_mydompet/features/periods/repositories/period_repository.dart';
import 'package:flutter_mydompet/features/settings/services/backup_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  test('patungan dibagi rata termasuk saya', () {
    expect(friendShare(total: 100000, friends: 2), 33333);
    expect(parseNames(' Ani, Budi ,,ani '), ['Ani', 'Budi']);
  });

  test('status lunas tersimpan dan cadangan lama tetap diterima', () async {
    final folder = await Directory.systemTemp.createTemp('dompetkos_utang');
    final path = p.join(folder.path, DatabaseHelper.fileName);
    var helper = DatabaseHelper(factory: databaseFactoryFfi, path: path);
    await DebtRepository(helper).insertAll([
      Debt(
        friendName: 'Ani',
        amount: 25000,
        direction: DebtDirection.owedToMe,
        date: DateTime(2026, 12, 30),
      ),
    ]);
    final id = (await DebtRepository(helper).getAll()).single.id!;
    await DebtRepository(helper).setPaid(id, DateTime(2026, 12, 31));
    await helper.close();

    helper = DatabaseHelper(factory: databaseFactoryFfi, path: path);
    expect((await DebtRepository(helper).getAll()).single.isPaid, isTrue);
    await DebtRepository(helper).setPaid(id, null);
    expect((await DebtRepository(helper).getAll()).single.isPaid, isFalse);

    await PeriodRepository(helper).insert(
      Period(
        startDate: DateTime(2026, 12, 29),
        expectedEndDate: DateTime(2027, 1, 29),
        initialBalance: 1500000,
        createdAt: DateTime(2026, 12, 29),
      ),
    );
    final service = BackupService(helper);
    final root = jsonDecode(await service.export()) as Map<String, dynamic>;
    (root['tables'] as Map).remove('debts');
    await service.restore(service.parse(jsonEncode(root)));
    expect(await DebtRepository(helper).getAll(), isEmpty);

    await helper.close();
    await folder.delete(recursive: true);
  });
}
