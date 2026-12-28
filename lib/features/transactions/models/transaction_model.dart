import '../../../core/models/transaction_type.dart';
import '../../../core/utils/date_formatter.dart';

class TransactionModel {
  const TransactionModel({
    required this.id,
    required this.periodId,
    required this.categoryId,
    this.billId,
    required this.type,
    required this.amount,
    required this.date,
    this.note,
    required this.createdAt,
    required this.updatedAt,
  });

  factory TransactionModel.fromMap(Map<String, Object?> map) =>
      TransactionModel(
        id: map['id'] as String,
        periodId: map['period_id'] as int,
        categoryId: map['category_id'] as int,
        billId: map['bill_id'] as int?,
        type: TransactionType.values.byName(map['type'] as String),
        amount: map['amount'] as int,
        date: DateFormatter.dariDatabase(map['date'] as String),
        note: map['note'] as String?,
        createdAt: DateTime.parse(map['created_at'] as String),
        updatedAt: DateTime.parse(map['updated_at'] as String),
      );

  final String id;
  final int periodId;
  final int categoryId;
  final int? billId;
  final TransactionType type;
  final int amount;
  final DateTime date;
  final String? note;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Salinan dengan isian formulir yang diubah.
  TransactionModel copyWith({
    int? categoryId,
    TransactionType? type,
    int? amount,
    DateTime? date,
    String? note,
  }) =>
      TransactionModel(
        id: id,
        periodId: periodId,
        categoryId: categoryId ?? this.categoryId,
        billId: billId,
        type: type ?? this.type,
        amount: amount ?? this.amount,
        date: date ?? this.date,
        note: note ?? this.note,
        createdAt: createdAt,
        updatedAt: DateTime.now(),
      );

  Map<String, Object?> toMap() => {
        'id': id,
        'period_id': periodId,
        'category_id': categoryId,
        'bill_id': billId,
        'type': type.name,
        'amount': amount,
        'date': DateFormatter.keDatabase(date),
        'note': note,
        'created_at': createdAt.toIso8601String(),
        'updated_at': updatedAt.toIso8601String(),
      };
}
