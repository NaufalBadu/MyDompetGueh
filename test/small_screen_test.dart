import 'package:flutter/material.dart';
import 'package:flutter_mydompet/core/database/database_helper.dart';
import 'package:flutter_mydompet/core/models/transaction_type.dart';
import 'package:flutter_mydompet/core/utils/date_formatter.dart';
import 'package:flutter_mydompet/core/widgets/empty_state.dart';
import 'package:flutter_mydompet/features/calendar/screens/calendar_screen.dart';
import 'package:flutter_mydompet/features/statistics/services/category_stats.dart';
import 'package:flutter_mydompet/features/statistics/widgets/category_chart.dart';
import 'package:flutter_mydompet/features/transactions/models/transaction_model.dart';
import 'package:flutter_mydompet/features/transactions/providers/transaction_provider.dart';
import 'package:flutter_mydompet/features/transactions/widgets/transaction_tile.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

final _transaction = TransactionModel(
  id: 'trx-1',
  periodId: 1,
  categoryId: 1,
  type: TransactionType.expense,
  amount: 999999999,
  date: DateTime(2026, 12, 30),
  createdAt: DateTime(2026, 12, 30),
  updatedAt: DateTime(2026, 12, 30),
);

class BigAmountProvider extends TransactionProvider {
  BigAmountProvider() : super(DatabaseHelper.instance);

  @override
  List<TransactionModel> get allTransactions => [_transaction];
}

/// HP kecil 320 x 568 dengan huruf 1,5 kali.
Future<void> pumpSmall(WidgetTester tester, Widget home) async {
  tester.view.physicalSize = const Size(320, 568);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        minScaleFactor: 1.5,
        maxScaleFactor: 1.5,
        child: child!,
      ),
      home: home,
    ),
  );
}

void main() {
  testWidgets('nominal besar tidak meluap di daftar', (tester) async {
    await DateFormatter.init();
    await pumpSmall(
      tester,
      Scaffold(
        body: ListView(
          children: [
            TransactionTile(
              transaction: _transaction,
              categoryName: 'Kuota & Internet',
            ),
            const CategoryChart(
              totals: [CategoryTotal(categoryId: 1, amount: 999999999)],
              categories: [],
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('tampilan kosong bisa digulir saat ruang sempit', (tester) async {
    await pumpSmall(
      tester,
      const Scaffold(
        body: SizedBox(
          height: 150,
          child: EmptyState(
            icon: Icons.search_off,
            title: 'Tidak ditemukan',
            message: 'Coba kata lain atau ubah filternya.',
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
  });

  testWidgets('kalender muat di layar kecil', (tester) async {
    await DateFormatter.init();
    await pumpSmall(
      tester,
      ChangeNotifierProvider<TransactionProvider>(
        create: (_) => BigAmountProvider(),
        child: CalendarScreen(today: DateTime(2026, 12, 30)),
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
