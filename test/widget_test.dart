import 'package:flutter/material.dart';
import 'package:flutter_mydompet/app.dart';
import 'package:flutter_mydompet/core/database/database_helper.dart';
import 'package:flutter_mydompet/core/models/transaction_type.dart';
import 'package:flutter_mydompet/core/utils/date_formatter.dart';
import 'package:flutter_mydompet/features/dashboard/screens/dashboard_screen.dart';
import 'package:flutter_mydompet/features/transactions/models/transaction_model.dart';
import 'package:flutter_mydompet/features/transactions/providers/transaction_provider.dart';
import 'package:flutter_mydompet/features/transactions/screens/transaction_detail_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Saldo tetap, tanpa database.
class FakeTransactionProvider extends TransactionProvider {
  FakeTransactionProvider() : super(DatabaseHelper.instance);

  @override
  int? get balance => 1500000;

  @override
  Future<void> load() async {}
}

class DeleteSpyProvider extends FakeTransactionProvider {
  String? deleted;

  @override
  List<TransactionModel> get transactions => [
        TransactionModel(
          id: 'trx-1',
          periodId: 1,
          categoryId: 1,
          type: TransactionType.expense,
          amount: 25000,
          date: DateTime(2026, 12, 29),
          createdAt: DateTime(2026, 12, 29),
          updatedAt: DateTime(2026, 12, 29),
        ),
      ];

  @override
  Future<void> delete(String id) async => deleted = id;
}

Widget app({required bool showOnboarding}) =>
    ChangeNotifierProvider<TransactionProvider>(
      create: (_) => FakeTransactionProvider(),
      child: DompetKosApp(showOnboarding: showOnboarding),
    );

void main() {
  testWidgets('beranda menampilkan saldo dan transaksi terakhir', (
    tester,
  ) async {
    await DateFormatter.init();
    await tester.pumpWidget(
      ChangeNotifierProvider<TransactionProvider>(
        create: (_) => DeleteSpyProvider(),
        child: const MaterialApp(home: DashboardScreen()),
      ),
    );

    expect(find.text('Rp1.500.000'), findsOneWidget);
    expect(find.text('Transaksi terakhir'), findsOneWidget);
    expect(find.text('-Rp25.000'), findsOneWidget);
  });

  testWidgets('hapus transaksi meminta konfirmasi dulu', (tester) async {
    await DateFormatter.init();
    final provider = DeleteSpyProvider();
    await tester.pumpWidget(
      ChangeNotifierProvider<TransactionProvider>.value(
        value: provider,
        child: const MaterialApp(home: TransactionDetailScreen(id: 'trx-1')),
      ),
    );

    await tester.tap(find.text('Hapus'));
    await tester.pumpAndSettle();
    expect(find.text('Hapus transaksi?'), findsOneWidget);

    await tester.tap(find.text('Batal'));
    await tester.pumpAndSettle();
    expect(provider.deleted, isNull);
  });

  testWidgets('onboarding 3 halaman tampil lalu disimpan selesai', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(app(showOnboarding: true));
    expect(find.text('Uang kos lebih terarah'), findsOneWidget);

    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
    expect(find.text('Tahu jatah harianmu'), findsOneWidget);

    await tester.tap(find.text('Lanjut'));
    await tester.pumpAndSettle();
    expect(find.text('Tagihan tidak terlupa'), findsOneWidget);

    await tester.tap(find.text('Mulai'));
    await tester.pumpAndSettle();
    expect(find.text('DompetKos'), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('onboarding_done'), isTrue);
  });

  testWidgets('onboarding tidak tampil lagi setelah selesai', (tester) async {
    await tester.pumpWidget(app(showOnboarding: false));
    expect(find.text('DompetKos'), findsOneWidget);
    expect(find.text('Lewati'), findsNothing);
  });

  testWidgets('navigasi bawah membuka 5 menu dan kembali ke Beranda', (
    tester,
  ) async {
    await tester.pumpWidget(app(showOnboarding: false));

    const halaman = {
      'Riwayat': 'Belum ada transaksi',
      'Statistik': 'Belum ada data',
      'Tagihan': 'Belum ada tagihan',
      'Pengaturan': 'Pengaturan segera hadir',
      'Beranda': 'Saldo saat ini',
    };
    for (final MapEntry(key: menu, value: isi) in halaman.entries) {
      await tester.tap(find.widgetWithText(NavigationDestination, menu));
      await tester.pumpAndSettle();
      expect(find.text(isi), findsOneWidget);
    }

    await tester.tap(find.widgetWithText(NavigationDestination, 'Tagihan'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Saldo saat ini'), findsOneWidget);
  });
}
