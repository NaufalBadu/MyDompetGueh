import '../../../core/models/transaction_type.dart';
import '../../../core/utils/date_formatter.dart';
import '../../transactions/models/transaction_model.dart';

/// Tabel transaksi untuk spreadsheet, urut dari yang terlama.
///
/// Pemisahnya titik koma karena Excel berbahasa Indonesia memakai itu.
/// Penanda BOM di awal membuat huruf selain ASCII terbaca benar.
String transactionsToCsv(
  List<TransactionModel> transactions, {
  required String Function(int categoryId) categoryName,
}) {
  final sorted = [...transactions]..sort((a, b) {
      final byDate = a.date.compareTo(b.date);
      return byDate != 0 ? byDate : a.createdAt.compareTo(b.createdAt);
    });

  final rows = [
    ['Tanggal', 'Jenis', 'Kategori', 'Nominal', 'Catatan'],
    for (final t in sorted)
      [
        DateFormatter.keDatabase(t.date),
        t.type == TransactionType.income ? 'Pemasukan' : 'Pengeluaran',
        _safe(categoryName(t.categoryId)),
        // Angka polos supaya bisa langsung dijumlahkan.
        '${t.amount}',
        _safe(t.note ?? ''),
      ],
  ];

  return '\uFEFF${rows.map((row) => row.map(_quote).join(';')).join('\r\n')}'
      '\r\n';
}

/// Teks berawalan tanda ini bisa dijalankan spreadsheet sebagai rumus.
String _safe(String text) =>
    text.startsWith(RegExp(r'[=+\-@\t\r]')) ? "'$text" : text;

String _quote(String value) => value.contains(RegExp('[;"\r\n]'))
    ? '"${value.replaceAll('"', '""')}"'
    : value;
