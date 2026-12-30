import 'package:flutter_mydompet/core/utils/greeting.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('salam mengikuti jam', () {
    String at(int hour) => greeting(DateTime(2026, 12, 30, hour));

    expect(at(3), 'Selamat malam');
    expect(at(4), 'Selamat pagi');
    expect(at(11), 'Selamat siang');
    expect(at(15), 'Selamat sore');
    expect(at(18), 'Selamat malam');
  });
}
