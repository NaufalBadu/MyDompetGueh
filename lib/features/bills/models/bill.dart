import '../../../core/utils/date_formatter.dart';

enum BillStatus { unpaid, paid }

class Bill {
  const Bill({
    this.id,
    required this.periodId,
    required this.name,
    required this.amount,
    required this.dueDate,
    this.status = BillStatus.unpaid,
    this.paidAt,
  });

  factory Bill.fromMap(Map<String, Object?> map) {
    final paidAt = map['paid_at'] as String?;
    return Bill(
      id: map['id'] as int,
      periodId: map['period_id'] as int,
      name: map['name'] as String,
      amount: map['amount'] as int,
      dueDate: DateFormatter.dariDatabase(map['due_date'] as String),
      status: BillStatus.values.byName(map['status'] as String),
      paidAt: paidAt == null ? null : DateTime.parse(paidAt),
    );
  }

  final int? id;
  final int periodId;
  final String name;
  final int amount;
  final DateTime dueDate;
  final BillStatus status;
  final DateTime? paidAt;

  Map<String, Object?> toMap() => {
        'id': ?id,
        'period_id': periodId,
        'name': name,
        'amount': amount,
        'due_date': DateFormatter.keDatabase(dueDate),
        'status': status.name,
        'paid_at': paidAt?.toIso8601String(),
      };
}
