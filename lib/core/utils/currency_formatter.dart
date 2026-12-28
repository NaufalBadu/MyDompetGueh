import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

/// Format dan baca nominal rupiah. Nominal selalu disimpan sebagai int.
abstract final class CurrencyFormatter {
  static final _rupiah = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp',
    decimalDigits: 0,
  );

  static final _angka = NumberFormat.decimalPattern('id_ID');

  /// 1500000 menjadi "Rp1.500.000".
  static String format(int nominal) => _rupiah.format(nominal);

  /// 1500000 menjadi "1.500.000", untuk kolom isian.
  static String formatAngka(int nominal) => _angka.format(nominal);

  /// "Rp 1.500.000" menjadi 1500000. Null kalau tidak ada angka.
  static int? parse(String teks) =>
      int.tryParse(teks.replaceAll(RegExp(r'[^0-9]'), ''));
}

/// Memberi titik ribuan saat pengguna mengetik nominal.
class RupiahInputFormatter extends TextInputFormatter {
  static const _maksDigit = 12;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final digit = newValue.text.replaceAll(RegExp(r'[^0-9]'), '');
    if (digit.isEmpty) return const TextEditingValue();
    if (digit.length > _maksDigit) return oldValue;

    final hasil = CurrencyFormatter.formatAngka(int.parse(digit));
    return TextEditingValue(
      text: hasil,
      selection: TextSelection.collapsed(offset: hasil.length),
    );
  }
}
