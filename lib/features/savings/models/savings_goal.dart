import '../../../core/utils/date_formatter.dart';

class SavingsGoal {
  const SavingsGoal({
    this.id,
    required this.name,
    required this.targetAmount,
    this.savedAmount = 0,
    this.targetDate,
    required this.createdAt,
  });

  factory SavingsGoal.fromMap(Map<String, Object?> map) {
    final targetDate = map['target_date'] as String?;
    return SavingsGoal(
      id: map['id'] as int,
      name: map['name'] as String,
      targetAmount: map['target_amount'] as int,
      savedAmount: map['saved_amount'] as int,
      targetDate:
          targetDate == null ? null : DateFormatter.dariDatabase(targetDate),
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  final int? id;
  final String name;
  final int targetAmount;
  final int savedAmount;
  final DateTime? targetDate;
  final DateTime createdAt;

  bool get isReached => savedAmount >= targetAmount;

  int get remaining => isReached ? 0 : targetAmount - savedAmount;

  /// 0 sampai 1, untuk batang progres.
  double get progress =>
      isReached || targetAmount <= 0 ? 1 : savedAmount / targetAmount;

  /// Dibulatkan ke bawah supaya tidak tertulis 100% sebelum tercapai.
  int get percent =>
      isReached || targetAmount <= 0 ? 100 : savedAmount * 100 ~/ targetAmount;

  /// Yang perlu disisihkan per hari sampai tanggal target, dibulatkan ke atas.
  /// Null kalau sudah tercapai, tanpa tanggal, atau tanggalnya sudah lewat.
  int? dailyNeeded(DateTime today) {
    final date = targetDate;
    if (date == null || isReached) return null;
    final days = DateTime.utc(date.year, date.month, date.day)
        .difference(DateTime.utc(today.year, today.month, today.day))
        .inDays;
    if (days < 0) return null;
    final divisor = days == 0 ? 1 : days;
    return (remaining + divisor - 1) ~/ divisor;
  }

  Map<String, Object?> toMap() => {
        'id': ?id,
        'name': name,
        'target_amount': targetAmount,
        'saved_amount': savedAmount,
        'target_date': targetDate == null
            ? null
            : DateFormatter.keDatabase(targetDate!),
        'created_at': createdAt.toIso8601String(),
      };
}
