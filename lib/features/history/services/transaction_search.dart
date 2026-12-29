import '../../transactions/models/transaction_model.dart';

/// Mencari di nama kategori, catatan, dan nominal. Huruf besar diabaikan.
List<TransactionModel> searchTransactions(
  List<TransactionModel> transactions,
  String query, {
  required String Function(int categoryId) categoryName,
}) {
  final words = query.trim().toLowerCase();
  if (words.isEmpty) return transactions;

  // "25000", "25.000", dan "Rp 25.000" dianggap mencari nominal.
  final isAmount = RegExp(r'^(rp)?[\s.]*\d[\d\s.]*$').hasMatch(words);
  final digits = words.replaceAll(RegExp(r'[^0-9]'), '');

  return transactions.where((t) {
    return categoryName(t.categoryId).toLowerCase().contains(words) ||
        (t.note?.toLowerCase().contains(words) ?? false) ||
        (isAmount && '${t.amount}'.contains(digits));
  }).toList();
}
