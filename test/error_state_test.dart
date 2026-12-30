import 'package:flutter/material.dart';
import 'package:flutter_mydompet/core/database/database_helper.dart';
import 'package:flutter_mydompet/features/debts/models/debt.dart';
import 'package:flutter_mydompet/features/debts/repositories/debt_repository.dart';
import 'package:flutter_mydompet/features/debts/screens/debts_screen.dart';
import 'package:flutter_test/flutter_test.dart';

/// Gagal sekali, lalu berhasil dengan daftar kosong.
class FailOnceRepository extends DebtRepository {
  FailOnceRepository() : super(DatabaseHelper.instance);

  bool _failed = false;

  @override
  Future<List<Debt>> getAll() async {
    if (_failed) return [];
    _failed = true;
    throw StateError('rusak');
  }
}

void main() {
  testWidgets('gagal memuat bisa dicoba lagi', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: DebtsScreen(repository: FailOnceRepository())),
    );
    await tester.pumpAndSettle();
    expect(find.text('Gagal memuat'), findsOneWidget);

    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Belum ada catatan'), findsOneWidget);
  });
}
