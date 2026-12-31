import 'dart:io';

import 'package:flutter_mydompet/core/database/database_helper.dart';
import 'package:flutter_mydompet/features/online/services/api_client.dart';
import 'package:flutter_mydompet/features/online/services/auto_backup.dart';
import 'package:flutter_mydompet/features/online/services/session_store.dart';
import 'package:flutter_mydompet/features/periods/models/period.dart';
import 'package:flutter_mydompet/features/periods/repositories/period_repository.dart';
import 'package:flutter_mydompet/features/transactions/providers/transaction_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Server tiruan yang hanya mencatat panggilan.
class FakeApi extends ApiClient {
  FakeApi() : super('http://localhost');

  int uploads = 0;
  final deleted = <int>[];

  @override
  Future<int> upload({required String name, required String data}) async =>
      ++uploads;

  @override
  Future<void> delete(int id) async => deleted.add(id);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(sqfliteFfiInit);

  late Directory folder;
  late DatabaseHelper helper;
  late FakeApi api;
  late AutoBackup backup;

  Future<void> addPeriod() => PeriodRepository(helper).insert(
        Period(
          startDate: DateTime(2026, 12, 31),
          expectedEndDate: DateTime(2027, 1, 31),
          initialBalance: 1500000,
          createdAt: DateTime(2026, 12, 31),
        ),
      );

  Future<void> login() => SessionStore.save(
        'http://localhost',
        const Account(token: 't', name: 'Budi', email: 'budi@contoh.com'),
      );

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    folder = await Directory.systemTemp.createTemp('dompetkos_auto');
    helper = DatabaseHelper(
      factory: databaseFactoryFfi,
      path: p.join(folder.path, DatabaseHelper.fileName),
    );
    api = FakeApi();
    backup = AutoBackup(helper, client: (_) => api);
  });

  tearDown(() async {
    await helper.close();
    await folder.delete(recursive: true);
  });

  test('tidak mengirim kalau belum login atau belum ada periode', () async {
    await addPeriod();
    await backup.run();
    expect(api.uploads, 0);
  });

  test('hanya mengirim saat data berubah, yang lama dihapus', () async {
    await login();
    await backup.run();
    expect(api.uploads, 0);

    await addPeriod();
    await backup.run();
    await backup.run();
    expect(api.uploads, 1);

    await TransactionProvider(helper).saveName('Budi');
    await backup.run();
    expect(api.uploads, 2);
    expect(api.deleted, [1]);
  });

  test('setelah login ulang, cadangan lama tidak dihapus', () async {
    await login();
    await addPeriod();
    await backup.run();

    await SessionStore.logout();
    await login();
    await backup.run();

    expect(api.uploads, 2);
    expect(api.deleted, isEmpty);
  });
}
