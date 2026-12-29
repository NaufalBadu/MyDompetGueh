import 'package:flutter/material.dart' show DateUtils;

import '../../../core/models/transaction_type.dart';
import '../../transactions/models/transaction_model.dart';

/// Pengeluaran dalam satu hari.
class DailyTotal {
  const DailyTotal({required this.date, required this.amount});

  final DateTime date;
  final int amount;
}

/// Pengeluaran per hari sampai [today], paling banyak [maxDays] hari dan
/// tidak lebih awal dari [start]. Hari tanpa pengeluaran tetap ada (nol).
List<DailyTotal> dailyExpenses(
  List<TransactionModel> transactions, {
  required DateTime start,
  required DateTime today,
  int maxDays = 7,
}) {
  final last = DateUtils.dateOnly(today);
  var first = DateUtils.addDaysToDate(last, 1 - maxDays);
  final begin = DateUtils.dateOnly(start);
  if (begin.isAfter(first)) first = begin;
  // Jam HP mundur: tetap tampilkan hari ini.
  if (first.isAfter(last)) first = last;

  return [
    for (var day = first;
        !day.isAfter(last);
        day = DateUtils.addDaysToDate(day, 1))
      DailyTotal(
        date: day,
        amount: transactions
            .where(
              (t) =>
                  t.type == TransactionType.expense &&
                  DateUtils.isSameDay(t.date, day),
            )
            .fold(0, (total, t) => total + t.amount),
      ),
  ];
}
