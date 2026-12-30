// Dipisah dari online_test.dart: testWidgets mengganti HttpClient dengan
// tiruan, sedangkan tes di sana butuh koneksi sungguhan ke server lokal.
import 'package:flutter/material.dart';
import 'package:flutter_mydompet/features/online/screens/online_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('halaman login tampil dan memeriksa isian', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MaterialApp(home: OnlineScreen()));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.tap(find.widgetWithText(FilledButton, 'Masuk'));
    await tester.pump();

    expect(find.text('Email tidak valid'), findsOneWidget);
    expect(find.text('Kata sandi wajib diisi'), findsOneWidget);
  });
}
