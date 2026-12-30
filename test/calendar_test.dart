import 'package:flutter/material.dart';
import 'package:flutter_mydompet/core/database/database_helper.dart';
import 'package:flutter_mydompet/core/models/transaction_type.dart';
import 'package:flutter_mydompet/core/utils/date_formatter.dart';
import 'package:flutter_mydompet/features/calendar/screens/calendar_screen.dart';
import 'package:flutter_mydompet/features/calendar/services/month_grid.dart';
import 'package:flutter_mydompet/features/transactions/models/transaction_model.dart';
import 'package:flutter_mydompet/features/transactions/providers/transaction_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

class OneDayProvider extends TransactionProvider {
  OneDayProvider() : super(DatabaseHelper.instance);

  @override
  List<TransactionModel> get allTransactions => [
        TransactionModel(
          id: 'trx-1',
          periodId: 1,
          categoryId: 1,
          type: TransactionType.expense,
          amount: 25000,
          date: DateTime(2026, 12, 15),
          createdAt: DateTime(2026, 12, 15),
          updatedAt: DateTime(2026, 12, 15),
        ),
      ];
}

void main() {
  test('kotak bulan mulai Senin dan kelipatan 7', () {
    // 1 Februari 2027 jatuh pada Senin.
    final february = monthGrid(DateTime(2027, 2));
    expect(february, hasLength(28));
    expect(february.first, DateTime(2027, 2));

    // 1 Januari 2027 jatuh pada Jumat.
    final january = monthGrid(DateTime(2027));
    expect(january.indexOf(DateTime(2027)), 4);
    expect(january.length % 7, 0);
    expect(january.nonNulls, hasLength(31));
  });

  testWidgets('memilih tanggal menampilkan transaksinya', (tester) async {
    await DateFormatter.init();
    tester.view.physicalSize = const Size(1080, 2400);
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      ChangeNotifierProvider<TransactionProvider>(
        create: (_) => OneDayProvider(),
        child: MaterialApp(
          home: CalendarScreen(today: DateTime(2026, 12, 30)),
        ),
      ),
    );
    expect(find.text('Tidak ada transaksi.'), findsOneWidget);

    await tester.tap(find.byKey(ValueKey(DateTime(2026, 12, 15))));
    await tester.pump();
    expect(find.text('-Rp25.000'), findsOneWidget);
    expect(find.text('Masuk Rp0, keluar Rp25.000'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
