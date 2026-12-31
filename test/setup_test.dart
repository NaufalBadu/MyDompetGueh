import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_mydompet/core/database/database_helper.dart';
import 'package:flutter_mydompet/core/utils/date_formatter.dart';
import 'package:flutter_mydompet/features/onboarding/repositories/user_repository.dart';
import 'package:flutter_mydompet/features/onboarding/screens/setup_screen.dart';
import 'package:flutter_mydompet/features/onboarding/services/setup_service.dart';
import 'package:flutter_mydompet/features/onboarding/services/setup_validator.dart';
import 'package:flutter_mydompet/features/periods/repositories/period_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() async {
    sqfliteFfiInit();
    await DateFormatter.init();
  });

  test('isian yang salah ditolak dengan pesan', () {
    expect(SetupValidator.name('   '), 'Nama wajib diisi');
    expect(SetupValidator.name('Budi'), isNull);
    expect(SetupValidator.balance(''), 'Saldo awal wajib diisi');
    expect(SetupValidator.balance('0'), 'Saldo awal harus lebih dari Rp0');
    expect(SetupValidator.balance('1.500.000'), isNull);
    expect(SetupValidator.expectedIncome(''), isNull);
    expect(SetupValidator.expectedIncome('0'), isNotNull);

    final start = DateTime(2026, 12, 29);
    expect(SetupValidator.endDate(start, null), isNotNull);
    expect(SetupValidator.endDate(start, start), isNotNull);
    expect(SetupValidator.endDate(start, DateTime(2027, 1, 29)), isNull);
  });

  test('menyimpan nama dan satu periode aktif', () async {
    final folder = await Directory.systemTemp.createTemp('dompetkos_setup');
    final helper = DatabaseHelper(
      factory: databaseFactoryFfi,
      path: p.join(folder.path, DatabaseHelper.fileName),
    );
    final service = SetupService(helper);

    expect(await service.isNeeded(), isTrue);
    for (var i = 0; i < 2; i++) {
      await service.save(
        name: ' Budi ',
        initialBalance: 1500000,
        startDate: DateTime(2026, 12, 29),
        endDate: DateTime(2027, 1, 29),
      );
    }

    expect(await service.isNeeded(), isFalse);
    expect((await UserRepository(helper).get())!.name, 'Budi');
    expect(await PeriodRepository(helper).getAll(), hasLength(1));

    await helper.close();
    await folder.delete(recursive: true);
  });

  testWidgets('formulir kosong tidak disimpan', (tester) async {
    var saved = false;
    await tester.pumpWidget(
      MaterialApp(
        home: SetupScreen(
          nextPage: const SizedBox(),
          onSave: ({
            required name,
            required initialBalance,
            required startDate,
            required endDate,
            expectedIncome,
          }) async {
            saved = true;
          },
        ),
      ),
    );

    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Mulai'));
    await tester.tap(find.widgetWithText(FilledButton, 'Mulai'));
    await tester.pump();

    expect(find.text('Nama wajib diisi'), findsOneWidget);
    expect(find.text('Saldo awal wajib diisi'), findsOneWidget);
    expect(find.text('Tanggal kiriman berikutnya wajib diisi'), findsOneWidget);
    expect(saved, isFalse);
  });
}
