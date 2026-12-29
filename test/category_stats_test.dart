import 'package:flutter_mydompet/core/models/transaction_type.dart';
import 'package:flutter_mydompet/features/statistics/services/category_stats.dart';
import 'package:flutter_mydompet/features/transactions/models/transaction_model.dart';
import 'package:flutter_test/flutter_test.dart';

TransactionModel trx(TransactionType type, int categoryId, int amount) =>
    TransactionModel(
      id: '$type-$categoryId-$amount',
      periodId: 1,
      categoryId: categoryId,
      type: type,
      amount: amount,
      date: DateTime(2026, 12, 29),
      createdAt: DateTime(2026, 12, 29),
      updatedAt: DateTime(2026, 12, 29),
    );

void main() {
  final data = [
    trx(TransactionType.expense, 1, 20000),
    trx(TransactionType.expense, 2, 50000),
    trx(TransactionType.expense, 1, 15000),
    trx(TransactionType.income, 9, 100000),
  ];

  test('total per jenis', () {
    expect(totalByType(data, TransactionType.expense), 85000);
    expect(totalByType(data, TransactionType.income), 100000);
    expect(totalByType(const [], TransactionType.expense), 0);
  });

  test('pengeluaran per kategori urut dari terbesar', () {
    final totals = totalsByCategory(data, TransactionType.expense);

    expect(totals.map((t) => t.categoryId), [2, 1]);
    expect(totals.map((t) => t.amount), [50000, 35000]);
  });

  test('label persen', () {
    expect(percentLabel(25, 100), '25%');
    expect(percentLabel(1, 1000), '<1%');
    expect(percentLabel(0, 0), '0%');
  });
}
