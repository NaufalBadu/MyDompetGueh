import '../../../core/models/transaction_type.dart';
import '../../transactions/models/transaction_model.dart';
import 'period.dart';

/// Ringkasan satu periode, dihitung dari transaksinya.
class PeriodSummary {
  PeriodSummary(this.period, List<TransactionModel> all)
      : transactions = all.where((t) => t.periodId == period.id).toList();

  final Period period;
  final List<TransactionModel> transactions;

  int get income => _total(TransactionType.income);

  int get expense => _total(TransactionType.expense);

  int get finalBalance => period.initialBalance + income - expense;

  int _total(TransactionType type) => transactions
      .where((t) => t.type == type)
      .fold(0, (total, t) => total + t.amount);
}
