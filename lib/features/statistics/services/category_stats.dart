import '../../../core/models/transaction_type.dart';
import '../../transactions/models/transaction_model.dart';

/// Jumlah nominal satu kategori.
class CategoryTotal {
  const CategoryTotal({required this.categoryId, required this.amount});

  final int categoryId;
  final int amount;
}

/// Total semua transaksi berjenis [type].
int totalByType(List<TransactionModel> transactions, TransactionType type) =>
    transactions
        .where((t) => t.type == type)
        .fold(0, (total, t) => total + t.amount);

/// Total per kategori untuk jenis [type], terbesar lebih dulu.
List<CategoryTotal> totalsByCategory(
  List<TransactionModel> transactions,
  TransactionType type,
) {
  final totals = <int, int>{};
  for (final t in transactions.where((t) => t.type == type)) {
    totals[t.categoryId] = (totals[t.categoryId] ?? 0) + t.amount;
  }
  return [
    for (final MapEntry(:key, :value) in totals.entries)
      CategoryTotal(categoryId: key, amount: value),
  ]..sort((a, b) => b.amount.compareTo(a.amount));
}

/// "25%". Bagian yang sangat kecil ditulis "<1%" supaya tidak terbaca nol.
String percentLabel(int amount, int total) {
  if (total <= 0) return '0%';
  final percent = amount * 100 / total;
  return percent > 0 && percent < 1 ? '<1%' : '${percent.round()}%';
}
