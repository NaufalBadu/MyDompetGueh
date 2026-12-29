import '../../../core/models/transaction_type.dart';
import '../../transactions/models/transaction_model.dart';

/// Pilihan filter Riwayat. Null berarti tidak disaring.
class TransactionFilter {
  const TransactionFilter({
    this.type,
    this.categoryId,
    this.from,
    this.to,
    this.periodId,
  });

  /// Nilai [periodId] untuk menampilkan semua periode.
  static const allPeriods = -1;

  final TransactionType? type;
  final int? categoryId;
  final DateTime? from;
  final DateTime? to;

  /// Null berarti periode berjalan.
  final int? periodId;

  /// Jumlah filter yang sedang dipakai.
  int get count => [type, categoryId, from, periodId].nonNulls.length;

  /// Periode dipilih lewat daftar asalnya, di sini hanya disaring kalau
  /// berupa satu periode tertentu. Tanggal awal dan akhir ikut dihitung.
  List<TransactionModel> apply(List<TransactionModel> transactions) =>
      transactions.where((t) {
        return (type == null || t.type == type) &&
            (categoryId == null || t.categoryId == categoryId) &&
            (from == null || !t.date.isBefore(from!)) &&
            (to == null || !t.date.isAfter(to!)) &&
            (periodId == null ||
                periodId == allPeriods ||
                t.periodId == periodId);
      }).toList();
}
