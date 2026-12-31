import 'package:flutter/material.dart';
import 'package:flutter_mydompet/app.dart';
import 'package:flutter_mydompet/core/database/database_helper.dart';
import 'package:flutter_mydompet/core/models/transaction_type.dart';
import 'package:flutter_mydompet/core/utils/date_formatter.dart';
import 'package:flutter_mydompet/features/bills/models/bill.dart';
import 'package:flutter_mydompet/features/bills/providers/bill_provider.dart';
import 'package:flutter_mydompet/features/bills/screens/bills_screen.dart';
import 'package:flutter_mydompet/features/dashboard/screens/dashboard_screen.dart';
import 'package:flutter_mydompet/features/history/screens/history_screen.dart';
import 'package:flutter_mydompet/features/periods/models/period.dart';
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
  Period? get period => FakeBillProvider().period;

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

/// Periode tetap tanpa tagihan, tanpa database.
class FakeBillProvider extends BillProvider {
  FakeBillProvider() : super(DatabaseHelper.instance);

  @override
  Period? get period => Period(
        id: 1,
        startDate: DateTime(2026, 12, 29),
        expectedEndDate: DateTime(2027, 1, 29),
        initialBalance: 1500000,
        createdAt: DateTime(2026, 12, 29),
      );

  @override
  Future<void> load() async {}
}

Widget app({required bool showOnboarding}) => MultiProvider(
      providers: [
        ChangeNotifierProvider<TransactionProvider>(
          create: (_) => FakeTransactionProvider(),
        ),
        ChangeNotifierProvider<BillProvider>(
          create: (_) => FakeBillProvider(),
        ),
      ],
      child: DompetKosApp(showOnboarding: showOnboarding),
    );

class UnpaidBillProvider extends FakeBillProvider {
  @override
  List<Bill> get bills => [
        Bill(
          id: 1,
          periodId: 1,
          name: 'Kos',
          amount: 500000,
          dueDate: DateTime(2027, 1, 10),
        ),
      ];
}

void main() {
  testWidgets('filter jenis diterapkan lalu di-reset', (tester) async {
    await DateFormatter.init();
    await tester.pumpWidget(
      ChangeNotifierProvider<TransactionProvider>(
        create: (_) => DeleteSpyProvider(),
        child: const MaterialApp(home: HistoryScreen()),
      ),
    );

    await tester.tap(find.byTooltip('Filter'));
    await tester.pumpAndSettle();
    // Yang terakhir ada di lembar filter, di atas pil Riwayat.
    await tester.tap(find.text('Masuk').last);
    await tester.pump();
    await tester.ensureVisible(find.text('Terapkan'));
    await tester.tap(find.text('Terapkan'));
    await tester.pumpAndSettle();
    expect(find.text('Tidak ditemukan'), findsOneWidget);

    await tester.tap(find.text('Reset 1 filter'));
    await tester.pump();
    expect(find.text('-Rp25.000'), findsOneWidget);
  });

  testWidgets('pencarian di Riwayat menyaring transaksi', (tester) async {
    await DateFormatter.init();
    await tester.pumpWidget(
      ChangeNotifierProvider<TransactionProvider>(
        create: (_) => DeleteSpyProvider(),
        child: const MaterialApp(home: HistoryScreen()),
      ),
    );

    await tester.enterText(find.byType(TextField), 'bensin');
    await tester.pump();
    expect(find.text('Tidak ditemukan'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '25.000');
    await tester.pump();
    expect(find.text('-Rp25.000'), findsOneWidget);
  });

  testWidgets('tombol Bayar meminta konfirmasi', (tester) async {
    await DateFormatter.init();
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<TransactionProvider>(
            create: (_) => FakeTransactionProvider(),
          ),
          ChangeNotifierProvider<BillProvider>(
            create: (_) => UnpaidBillProvider(),
          ),
        ],
        child: const MaterialApp(home: BillsScreen()),
      ),
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Bayar'));
    await tester.pumpAndSettle();

    expect(find.text('Bayar tagihan?'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('formulir tagihan terbuka dari menu Tagihan', (tester) async {
    await tester.pumpWidget(app(showOnboarding: false));
    await tester.tap(find.byKey(const ValueKey('menu-Tagihan')));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FloatingActionButton, 'Tambah'));
    await tester.pumpAndSettle();

    expect(find.text('Tambah Tagihan'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('beranda menampilkan saldo, dana aman, transaksi terakhir', (
    tester,
  ) async {
    await DateFormatter.init();
    // Layar tinggi supaya semua baris daftar ikut dibangun.
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<TransactionProvider>(
            create: (_) => DeleteSpyProvider(),
          ),
          ChangeNotifierProvider<BillProvider>(
            create: (_) => UnpaidBillProvider(),
          ),
        ],
        child: const MaterialApp(home: DashboardScreen()),
      ),
    );
    expect(find.text('Dana aman'), findsOneWidget);
    expect(find.text('Rp1.000.000'), findsOneWidget);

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
      'Atur': 'Kelola kategori',
      'Beranda': 'Saldo saat ini',
    };
    for (final MapEntry(key: menu, value: isi) in halaman.entries) {
      await tester.tap(find.byKey(ValueKey('menu-$menu')));
      await tester.pumpAndSettle();
      expect(find.text(isi), findsOneWidget);
    }

    await tester.tap(find.byKey(const ValueKey('menu-Tagihan')));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Saldo saat ini'), findsOneWidget);
  });
}
