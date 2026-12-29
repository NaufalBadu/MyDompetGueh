import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_mydompet/core/database/database_helper.dart';
import 'package:flutter_mydompet/core/models/transaction_type.dart';
import 'package:flutter_mydompet/features/periods/models/period.dart';
import 'package:flutter_mydompet/features/periods/repositories/period_repository.dart';
import 'package:flutter_mydompet/features/settings/services/data_reset_service.dart';
import 'package:flutter_mydompet/features/settings/widgets/wipe_dialog.dart';
import 'package:flutter_mydompet/features/transactions/providers/transaction_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(sqfliteFfiInit);

  test('semua data hilang dan kategori bawaan kembali', () async {
    final folder = await Directory.systemTemp.createTemp('dompetkos_hapus');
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
    final jumlahBawaan = provider.allCategories.length;
    await provider.saveName('Budi');
    await provider.addCategory(
      name: 'Laundry',
      color: '#62D99B',
      type: TransactionType.expense,
    );
    await provider.add(
      type: TransactionType.expense,
      amount: 10000,
      categoryId: provider.allCategories.first.id!,
      date: DateTime(2026, 12, 29),
    );

    await DataResetService(helper).wipe();
    await provider.load();

    expect(provider.period, isNull);
    expect(provider.balance, isNull);
    expect(provider.userName, isNull);
    expect(provider.allTransactions, isEmpty);
    expect(provider.allCategories.length, jumlahBawaan);

    await helper.close();
    await folder.delete(recursive: true);
  });

  testWidgets('tombol hapus baru aktif setelah kata kunci diketik', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: WipeDialog())),
    );
    final tombol = find.widgetWithText(TextButton, 'Hapus semua');
    expect(tester.widget<TextButton>(tombol).onPressed, isNull);

    await tester.enterText(find.byType(TextField), 'hapus');
    await tester.pump();
    expect(tester.widget<TextButton>(tombol).onPressed, isNotNull);
  });
}
