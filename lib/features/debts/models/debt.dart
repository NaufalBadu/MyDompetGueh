import '../../../core/utils/date_formatter.dart';

/// [owedToMe]: teman berutang ke saya. [iOwe]: saya berutang ke teman.
enum DebtDirection { owedToMe, iOwe }

class Debt {
  const Debt({
    this.id,
    required this.friendName,
    required this.amount,
    required this.direction,
    this.note,
    required this.date,
    this.paidAt,
  });

  factory Debt.fromMap(Map<String, Object?> map) {
    final paidAt = map['paid_at'] as String?;
    return Debt(
      id: map['id'] as int,
      friendName: map['friend_name'] as String,
      amount: map['amount'] as int,
      direction: DebtDirection.values.byName(map['direction'] as String),
      note: map['note'] as String?,
      date: DateFormatter.dariDatabase(map['date'] as String),
      paidAt: paidAt == null ? null : DateTime.parse(paidAt),
    );
  }

  final int? id;
  final String friendName;
  final int amount;
  final DebtDirection direction;
  final String? note;
  final DateTime date;

  /// Null berarti belum lunas.
  final DateTime? paidAt;

  bool get isPaid => paidAt != null;

  Map<String, Object?> toMap() => {
        'id': ?id,
        'friend_name': friendName,
        'amount': amount,
        'direction': direction.name,
        'note': note,
        'date': DateFormatter.keDatabase(date),
        'paid_at': paidAt?.toIso8601String(),
      };
}
