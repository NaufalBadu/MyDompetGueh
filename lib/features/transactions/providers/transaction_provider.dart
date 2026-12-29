import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/database_helper.dart';
import '../../../core/models/transaction_type.dart';
import '../../periods/models/period.dart';
import '../../periods/repositories/period_repository.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../repositories/category_repository.dart';
import '../repositories/transaction_repository.dart';

/// Saldo periode aktif dan penambahan transaksi.
class TransactionProvider extends ChangeNotifier {
  TransactionProvider(DatabaseHelper helper)
      : _periods = PeriodRepository(helper),
        _categories = CategoryRepository(helper),
        _transactions = TransactionRepository(helper);

  final PeriodRepository _periods;
  final CategoryRepository _categories;
  final TransactionRepository _transactions;

  Period? _period;
  int? _balance;

  Period? get period => _period;

  /// Null selama belum dimuat atau belum ada periode aktif.
  int? get balance => _balance;

  /// Saldo = saldo awal + pemasukan - pengeluaran.
  Future<void> load() async {
    final period = await _periods.getActive();
    int? balance;
    if (period != null) {
      final income =
          await _transactions.total(period.id!, TransactionType.income);
      final expense =
          await _transactions.total(period.id!, TransactionType.expense);
      balance = period.initialBalance + income - expense;
    }
    _period = period;
    _balance = balance;
    notifyListeners();
  }

  Future<List<CategoryModel>> categories(TransactionType type) =>
      _categories.getByType(type);

  Future<void> add({
    required TransactionType type,
    required int amount,
    required int categoryId,
    required DateTime date,
    String? note,
  }) async {
    final period = _period;
    if (period == null) throw StateError('Belum ada periode aktif');

    final now = DateTime.now();
    final trimmed = note?.trim() ?? '';
    await _transactions.insert(
      TransactionModel(
        id: const Uuid().v4(),
        periodId: period.id!,
        categoryId: categoryId,
        type: type,
        amount: amount,
        date: date,
        note: trimmed.isEmpty ? null : trimmed,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await load();
  }
}
