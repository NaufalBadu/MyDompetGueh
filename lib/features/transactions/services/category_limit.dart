import '../../../core/models/transaction_type.dart';
import '../../../core/utils/currency_formatter.dart';
import '../models/category_model.dart';
import '../models/transaction_model.dart';

/// Pemakaian batas satu kategori dalam periode berjalan.
class CategoryLimit {
  const CategoryLimit({
    required this.category,
    required this.limit,
    required this.spent,
  });

  /// Mulai diperingatkan saat pemakaian mencapai persentase ini.
  static const warningPercent = 80;

  final CategoryModel category;
  final int limit;
  final int spent;

  bool get isOver => spent > limit;

  bool get isNear => !isOver && spent * 100 >= limit * warningPercent;

  bool get needsWarning => isOver || isNear;

  int get percent => spent * 100 ~/ limit;

  String get message {
    final name = category.name;
    if (isOver) {
      return '$name melewati batas '
          '${CurrencyFormatter.format(spent - limit)}.';
    }
    if (spent == limit) return 'Batas $name sudah habis.';
    return '$name sudah $percent% dari batas, sisa '
        '${CurrencyFormatter.format(limit - spent)}.';
  }
}

/// Batas semua kategori yang punya batas. [transactions] milik satu periode.
List<CategoryLimit> categoryLimits(
  List<CategoryModel> categories,
  List<TransactionModel> transactions,
) =>
    [
      for (final category in categories)
        if (category.type == TransactionType.expense &&
            (category.budgetLimit ?? 0) > 0)
          CategoryLimit(
            category: category,
            limit: category.budgetLimit!,
            spent: transactions
                .where(
                  (t) =>
                      t.type == TransactionType.expense &&
                      t.categoryId == category.id,
                )
                .fold(0, (total, t) => total + t.amount),
          ),
    ];
