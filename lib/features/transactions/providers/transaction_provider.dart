import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/database_helper.dart';
import '../../../core/models/transaction_type.dart';
import '../../onboarding/repositories/user_repository.dart';
import '../../periods/models/period.dart';
import '../../periods/repositories/period_repository.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';
import '../repositories/category_repository.dart';
import '../repositories/transaction_repository.dart';
import '../services/category_limit.dart';

/// Saldo dan transaksi periode aktif.
class TransactionProvider extends ChangeNotifier {
  TransactionProvider(DatabaseHelper helper)
      : _periods = PeriodRepository(helper),
        _categories = CategoryRepository(helper),
        _users = UserRepository(helper),
        _transactions = TransactionRepository(helper);

  final PeriodRepository _periods;
  final CategoryRepository _categories;
  final UserRepository _users;
  final TransactionRepository _transactions;

  Period? _period;
  String? _userName;
  int? _balance;
  List<TransactionModel> _list = const [];
  List<TransactionModel> _allList = const [];
  List<Period> _periodList = const [];
  List<CategoryModel> _categoryList = const [];

  Period? get period => _period;

  String? get userName => _userName;

  /// Null selama belum dimuat atau belum ada periode aktif.
  int? get balance => _balance;

  /// Terbaru lebih dulu.
  List<TransactionModel> get transactions => _list;

  /// Transaksi semua periode, untuk filter Riwayat.
  List<TransactionModel> get allTransactions => _allList;

  List<Period> get periods => _periodList;

  List<CategoryModel> get allCategories => _categoryList;

  String categoryName(int id) {
    for (final category in _categoryList) {
      if (category.id == id) return category.name;
    }
    return 'Lainnya';
  }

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
    final categoryList = [
      for (final type in TransactionType.values)
        ...await _categories.getByType(type),
    ];
    final allList = await _transactions.getAll();
    final periodList = await _periods.getAll();
    _userName = (await _users.get())?.name;
    _list = list;
    _allList = allList;
    _periodList = periodList;
    _categoryList = categoryList;
    _period = period;
    _balance = balance;
    notifyListeners();
  }

  /// [today] hanya diisi saat testing.
  Future<void> startNewPeriod({
    required int income,
    required DateTime endDate,
    int? expectedIncome,
    DateTime? today,
  }) async {
    final period = _period;
    if (period == null) throw StateError('Belum ada periode aktif');

    final now = today ?? DateTime.now();
    await _periods.startNew(
      period.id!,
      startDate: DateTime(now.year, now.month, now.day),
      endDate: endDate,
      income: income,
      expectedIncome: expectedIncome,
      createdAt: now,
    );
    await load();
  }

  Future<List<CategoryModel>> categories(TransactionType type) =>
      _categories.getByType(type);

  /// Jumlah transaksi yang memakai kategori ini, di semua periode.
  int categoryUsage(int id) =>
      allTransactions.where((t) => t.categoryId == id).length;

  Future<void> saveName(String name) async {
    await _users.saveName(name.trim());
    await load();
  }

  Future<void> addCategory({
    required String name,
    required String color,
    required TransactionType type,
  }) async {
    await _categories.insert(
      CategoryModel(
        name: name.trim(),
        icon: 'more_horiz',
        color: color,
        type: type,
      ),
    );
    await load();
  }

  Future<void> updateCategory(
    CategoryModel original, {
    required String name,
    required String color,
  }) async {
    await _categories.update(
      CategoryModel(
        id: original.id,
        name: name.trim(),
        icon: original.icon,
        color: color,
        type: original.type,
      ),
    );
    await load();
  }

  /// Batas kategori pada periode berjalan.
  List<CategoryLimit> get limits => categoryLimits(allCategories, transactions);

  Future<void> setCategoryLimit(int id, int? limit) async {
    await _categories.setLimit(id, limit);
    await load();
  }

  Future<void> deleteCategory(int id) async {
    await _categories.delete(id);
    await load();
  }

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
