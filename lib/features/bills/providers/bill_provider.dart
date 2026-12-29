import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../../../core/database/database_helper.dart';
import '../../periods/models/period.dart';
import '../../periods/repositories/period_repository.dart';
import '../models/bill.dart';
import '../repositories/bill_repository.dart';

/// Tagihan periode aktif.
class BillProvider extends ChangeNotifier {
  BillProvider(DatabaseHelper helper)
      : _periods = PeriodRepository(helper),
        _repository = BillRepository(helper);

  final PeriodRepository _periods;
  final BillRepository _repository;

  Period? _period;
  List<Bill> _list = const [];

  /// Null selama belum dimuat atau belum ada periode aktif.
  Period? get period => _period;

  /// Jatuh tempo terdekat lebih dulu.
  List<Bill> get bills => _list;

  Future<void> load() async {
    final period = await _periods.getActive();
    final list = period == null
        ? <Bill>[]
        : await _repository.getByPeriod(period.id!);
    _period = period;
    _list = list;
    notifyListeners();
  }

  Future<void> add({
    required String name,
    required int amount,
    required DateTime dueDate,
  }) async {
    final period = _period;
    if (period == null) throw StateError('Belum ada periode aktif');

    await _repository.insert(
      Bill(
        periodId: period.id!,
        name: name.trim(),
        amount: amount,
        dueDate: dueDate,
      ),
    );
    await load();
  }

  Future<void> update(
    Bill original, {
    required String name,
    required int amount,
    required DateTime dueDate,
  }) async {
    await _repository.update(
      Bill(
        id: original.id,
        periodId: original.periodId,
        name: name.trim(),
        amount: amount,
        dueDate: dueDate,
        status: original.status,
        paidAt: original.paidAt,
      ),
    );
    await load();
  }

  Future<void> pay(Bill bill) async {
    await _repository.pay(
      bill.id!,
      transactionId: const Uuid().v4(),
      paidAt: DateTime.now(),
    );
    await load();
  }

  Future<void> delete(int id) async {
    await _repository.delete(id);
    await load();
  }
}
