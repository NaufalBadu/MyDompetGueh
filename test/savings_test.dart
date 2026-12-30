import 'dart:io';

import 'package:flutter_mydompet/core/database/database_helper.dart';
import 'package:flutter_mydompet/features/savings/models/savings_goal.dart';
import 'package:flutter_mydompet/features/savings/repositories/savings_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

SavingsGoal goal({int saved = 0, DateTime? date}) => SavingsGoal(
      name: 'Laptop',
      targetAmount: 1000000,
      savedAmount: saved,
      targetDate: date,
      createdAt: DateTime(2026, 12, 30),
    );

void main() {
  setUpAll(sqfliteFfiInit);

  test('progres dan persen', () {
    expect(goal(saved: 250000).percent, 25);
    expect(goal(saved: 250000).progress, 0.25);
    expect(goal(saved: 999999).percent, 99);
    expect(goal(saved: 1200000).progress, 1);
    expect(goal(saved: 1200000).remaining, 0);
  });

  test('kebutuhan per hari', () {
    final today = DateTime(2026, 12, 30, 15);

    expect(goal(date: DateTime(2027, 1, 2)).dailyNeeded(today), 333334);
    expect(goal(date: DateTime(2026, 12, 30)).dailyNeeded(today), 1000000);
    expect(goal(date: DateTime(2026, 12, 29)).dailyNeeded(today), isNull);
    expect(goal().dailyNeeded(today), isNull);
  });

  test('nabung, ambil, dan ubah target', () async {
    final folder = await Directory.systemTemp.createTemp('dompetkos_tabung');
    final helper = DatabaseHelper(
      factory: databaseFactoryFfi,
      path: p.join(folder.path, DatabaseHelper.fileName),
    );
    final repository = SavingsRepository(helper);
    await repository.insert(goal());
    final id = (await repository.getAll()).single.id!;

    await repository.addSaved(id, 300000);
    await repository.addSaved(id, -100000);
    await expectLater(repository.addSaved(id, -500000), throwsStateError);
    // Mengubah target tidak boleh menimpa uang terkumpul.
    await repository.update(
      SavingsGoal(
        id: id,
        name: 'HP',
        targetAmount: 2000000,
        createdAt: DateTime(2026, 12, 30),
      ),
    );

    final saved = (await repository.getAll()).single;
    expect(saved.name, 'HP');
    expect(saved.savedAmount, 200000);
    expect(saved.percent, 10);

    await repository.delete(id);
    expect(await repository.getAll(), isEmpty);
    await helper.close();
    await folder.delete(recursive: true);
  });
}
