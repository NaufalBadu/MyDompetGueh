import 'package:flutter_mydompet/core/models/transaction_type.dart';
import 'package:flutter_mydompet/features/statistics/services/daily_stats.dart';
import 'package:flutter_mydompet/features/statistics/services/period_comparison.dart';
import 'package:flutter_mydompet/features/transactions/models/transaction_model.dart';
import 'package:flutter_test/flutter_test.dart';

TransactionModel expense(int amount, DateTime date) => TransactionModel(
      id: '$amount-$date',
      periodId: 1,
      categoryId: 1,
      type: TransactionType.expense,
      amount: amount,
      date: date,
      createdAt: date,
      updatedAt: date,
    );

void main() {
  test('hari pertama periode hanya satu batang', () {
    final days = dailyExpenses(
      [expense(10000, DateTime(2026, 12, 29))],
      start: DateTime(2026, 12, 29),
      today: DateTime(2026, 12, 29, 20),
    );

    expect(days.map((d) => d.amount), [10000]);
  });

  test('paling banyak 7 hari, hari kosong bernilai nol, lintas tahun', () {
    final days = dailyExpenses(
      [
        expense(5000, DateTime(2027, 1, 3)),
        expense(7000, DateTime(2027, 1, 3)),
        expense(9000, DateTime(2026, 12, 20)),
      ],
      start: DateTime(2026, 12, 1),
      today: DateTime(2027, 1, 3),
    );

    expect(days.length, 7);
    expect(days.first.date, DateTime(2026, 12, 28));
    expect(days.map((d) => d.amount), [0, 0, 0, 0, 0, 0, 12000]);
  });

  test('perbandingan memakai rata-rata per hari', () {
    const naik = PeriodComparison(
      currentExpense: 60000,
      currentDays: 2,
      previousExpense: 600000,
      previousDays: 30,
    );

    expect(naik.currentAverage, 30000);
    expect(naik.previousAverage, 20000);
    expect(naik.changePercent, 50);
  });

  test('periode lalu kosong tidak membagi dengan nol', () {
    const kosong = PeriodComparison(
      currentExpense: 10000,
      currentDays: 0,
      previousExpense: 0,
      previousDays: 0,
    );

    expect(kosong.changePercent, isNull);
    expect(kosong.currentAverage, 10000);
  });
}
