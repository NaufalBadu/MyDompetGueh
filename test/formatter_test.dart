import 'package:flutter/services.dart';
import 'package:flutter_mydompet/core/utils/currency_formatter.dart';
import 'package:flutter_mydompet/core/utils/date_formatter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUpAll(DateFormatter.init);

  test('format rupiah', () {
    expect(CurrencyFormatter.format(0), 'Rp0');
    expect(CurrencyFormatter.format(1500000), 'Rp1.500.000');
    expect(CurrencyFormatter.format(-25000), '-Rp25.000');
  });

  test('baca nominal dari teks', () {
    expect(CurrencyFormatter.parse('Rp 1.500.000'), 1500000);
    expect(CurrencyFormatter.parse(''), isNull);
  });

  test('titik ribuan saat mengetik', () {
    final hasil = RupiahInputFormatter().formatEditUpdate(
      TextEditingValue.empty,
      const TextEditingValue(text: '25000'),
    );
    expect(hasil.text, '25.000');
  });

  test('format tanggal', () {
    final tanggal = DateTime(2027, 1, 8);
    expect(DateFormatter.panjang(tanggal), '8 Januari 2027');
    expect(DateFormatter.keDatabase(tanggal), '2027-01-08');
    expect(DateFormatter.dariDatabase('2027-01-08'), tanggal);
  });
}
