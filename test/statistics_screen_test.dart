import 'package:flutter/material.dart';
import 'package:flutter_mydompet/core/database/database_helper.dart';
import 'package:flutter_mydompet/core/models/transaction_type.dart';
import 'package:flutter_mydompet/core/utils/date_formatter.dart';
import 'package:flutter_mydompet/features/periods/models/period.dart';
import 'package:flutter_mydompet/features/statistics/screens/statistics_screen.dart';
import 'package:flutter_mydompet/features/transactions/models/transaction_model.dart';
import 'package:flutter_mydompet/features/transactions/providers/transaction_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

/// Satu periode berjalan dengan satu pengeluaran, tanpa database.
class OneExpenseProvider extends TransactionProvider {
  OneExpenseProvider() : super(DatabaseHelper.instance);

  final _today = DateTime.now();

  @override
  Period? get period => Period(
        id: 1,
        startDate: _today,
        expectedEndDate: _today.add(const Duration(days: 30)),
        initialBalance: 1500000,
        createdAt: _today,
      );

  @override
  List<Period> get periods => [period!];

  @override
  List<TransactionModel> get transactions => [
        TransactionModel(
          id: 'trx-1',
          periodId: 1,
          categoryId: 1,
          type: TransactionType.expense,
          amount: 25000,
          date: _today,
          createdAt: _today,
          updatedAt: _today,
        ),
      ];
}

void main() {
  testWidgets('statistik tetap benar dengan satu transaksi', (tester) async {
    await DateFormatter.init();
    tester.view.physicalSize = const Size(1080, 4000);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ChangeNotifierProvider<TransactionProvider>(
        create: (_) => OneExpenseProvider(),
        child: const MaterialApp(home: StatisticsScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('7 hari terakhir'), findsOneWidget);
    expect(find.text('Total pengeluaran'), findsOneWidget);
    expect(
      find.text('Perbandingan muncul setelah kamu menutup satu periode.'),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
