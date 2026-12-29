import 'package:flutter_mydompet/core/models/transaction_type.dart';
import 'package:flutter_mydompet/features/history/services/transaction_search.dart';
import 'package:flutter_mydompet/features/transactions/models/transaction_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TransactionModel trx(String id, int category, int amount, [String? note]) =>
      TransactionModel(
        id: id,
        periodId: 1,
        categoryId: category,
        type: TransactionType.expense,
        amount: amount,
        date: DateTime(2026, 12, 29),
        note: note,
        createdAt: DateTime(2026, 12, 29),
        updatedAt: DateTime(2026, 12, 29),
      );

  final data = [
    trx('a', 1, 25000, 'Nasi goreng'),
    trx('b', 2, 10000),
    trx('c', 1, 125000, 'Belanja 2 minggu'),
  ];

  List<String> cari(String query) => searchTransactions(
        data,
        query,
        categoryName: (id) => id == 1 ? 'Makan & Minum' : 'Transportasi',
      ).map((t) => t.id).toList();

  test('cari berdasarkan kategori, catatan, dan nominal', () {
    expect(cari(''), ['a', 'b', 'c']);
    expect(cari('TRANSPORT'), ['b']);
    expect(cari(' goreng '), ['a']);
    expect(cari('Rp 25.000'), ['a', 'c']);
    // Angka di dalam kalimat tidak dianggap nominal.
    expect(cari('2 minggu'), ['c']);
    expect(cari('bensin'), isEmpty);
  });
}
