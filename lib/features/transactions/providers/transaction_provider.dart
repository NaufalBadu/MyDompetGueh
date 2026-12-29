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

/// Saldo dan transaksi periode aktif.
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
  List<TransactionModel> _list = const [];
  Map<int, String> _categoryNames = const {};

  Period? get period => _period;

  /// Null selama belum dimuat atau belum ada periode aktif.
  int? get balance => _balance;

  /// Terbaru lebih dulu.
  List<TransactionModel> get transactions => _list;

  String categoryName(int id) => _categoryNames[id] ?? 'Lainnya';

  TransactionModel? find(String id) {
    for (final transaction in transactions) {
      if (transaction.id == id) return transaction;
    }
    return null;
  }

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
    final list = period == null
        ? <TransactionModel>[]
        : await _transactions.getByPeriod(period.id!);
    final names = <int, String>{
      for (final type in TransactionType.values)
        for (final category in await _categories.getByType(type))
          category.id!: category.name,
    };
    _list = list;
    _categoryNames = names;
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

  /// Id, periode, dan tagihan transaksi lama dipertahankan.
  Future<void> update(
    TransactionModel original, {
    required TransactionType type,
    required int amount,
    required int categoryId,
    required DateTime date,
    String? note,
  }) async {
    final trimmed = note?.trim() ?? '';
    await _transactions.update(
      TransactionModel(
        id: original.id,
        periodId: original.periodId,
        categoryId: categoryId,
        billId: original.billId,
        type: type,
        amount: amount,
        date: date,
        // Bukan copyWith, supaya catatan bisa dikosongkan.
        note: trimmed.isEmpty ? null : trimmed,
        createdAt: original.createdAt,
        updatedAt: DateTime.now(),
      ),
    );
    await load();
  }

  Future<void> delete(String id) async {
    await _transactions.delete(id);
    await load();
  }
}
