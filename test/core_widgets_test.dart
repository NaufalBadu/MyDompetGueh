import 'package:flutter/material.dart';
import 'package:flutter_mydompet/core/widgets/custom_button.dart';
import 'package:flutter_mydompet/core/widgets/empty_state.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _bungkus(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('tombol yang sedang memuat tidak bisa ditekan', (tester) async {
    var ditekan = 0;
    await tester.pumpWidget(
      _bungkus(
        CustomButton(
          label: 'Simpan',
          isLoading: true,
          onPressed: () => ditekan++,
        ),
      ),
    );

    await tester.tap(find.byType(FilledButton));

    expect(ditekan, 0);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('tampilan kosong menampilkan judul dan pesan', (tester) async {
    await tester.pumpWidget(
      _bungkus(
        const EmptyState(
          icon: Icons.receipt_long,
          title: 'Belum ada data',
          message: 'Tambahkan dulu.',
        ),
      ),
    );

    expect(find.text('Belum ada data'), findsOneWidget);
    expect(find.text('Tambahkan dulu.'), findsOneWidget);
  });
}
