import 'package:dompetkos/app.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('aplikasi terbuka dan menampilkan namanya', (tester) async {
    await tester.pumpWidget(const DompetKosApp());
    expect(find.text('DompetKos'), findsOneWidget);
  });
}
