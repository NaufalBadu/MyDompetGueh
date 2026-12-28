import '../../../core/utils/currency_formatter.dart';

/// Aturan isian pengaturan awal. Null berarti isian diterima.
abstract final class SetupValidator {
  static const maxNameLength = 30;

  static String? name(String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return 'Nama wajib diisi';
    if (name.length > maxNameLength) {
      return 'Nama maksimal $maxNameLength huruf';
    }
    return null;
  }

  static String? balance(String? value) {
    final amount = CurrencyFormatter.parse(value ?? '');
    if (amount == null) return 'Saldo awal wajib diisi';
    if (amount <= 0) return 'Saldo awal harus lebih dari Rp0';
    return null;
  }

  /// Boleh kosong, tetapi kalau diisi tidak boleh nol.
  static String? expectedIncome(String? value) {
    if (value == null || value.isEmpty) return null;
    final amount = CurrencyFormatter.parse(value) ?? 0;
    return amount > 0 ? null : 'Isi lebih dari Rp0 atau kosongkan';
  }

  static String? endDate(DateTime start, DateTime? end) {
    if (end == null) return 'Tanggal kiriman berikutnya wajib diisi';
    if (!end.isAfter(start)) return 'Harus setelah tanggal mulai';
    return null;
  }
}
