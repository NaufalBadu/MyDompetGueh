import 'dart:io';

import 'package:flutter_mydompet/core/database/database_helper.dart';
import 'package:flutter_mydompet/core/database/database_tables.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  late Directory folder;
  late DatabaseHelper helper;

  DatabaseHelper buatHelper() => DatabaseHelper(
        factory: databaseFactoryFfi,
        path: p.join(folder.path, DatabaseHelper.fileName),
      );

  setUpAll(sqfliteFfiInit);

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('dompetkos_test');
    helper = buatHelper();
  });

  tearDown(() async {
    await helper.close();
    await folder.delete(recursive: true);
  });

  test('kategori bawaan terisi', () async {
    final db = await helper.database;
    expect(await db.query(Tables.categories), hasLength(11));
  });

  test('data tetap ada setelah database ditutup', () async {
    var db = await helper.database;
    await db.insert(Tables.users, {
      'name': 'Naufal',
      'created_at': '2026-12-28',
    });
    await helper.close();

    helper = buatHelper();
    db = await helper.database;
    expect((await db.query(Tables.users)).single['name'], 'Naufal');
  });

  test('foreign key menolak periode yang tidak ada', () async {
    final db = await helper.database;

    await expectLater(
      db.insert(Tables.bills, {
        'period_id': 99,
        'name': 'Kos',
        'amount': 500000,
        'due_date': '2027-01-05',
      }),
      throwsA(isA<DatabaseException>()),
    );
  });

  test('hanya boleh satu periode aktif', () async {
    final db = await helper.database;
    const periode = {
      'start_date': '2026-12-08',
      'expected_end_date': '2027-01-08',
      'initial_balance': 1500000,
      'status': 'active',
      'created_at': '2026-12-08',
    };
    await db.insert(Tables.periods, periode);

    await expectLater(
      db.insert(Tables.periods, periode),
      throwsA(isA<DatabaseException>()),
    );
  });
}
