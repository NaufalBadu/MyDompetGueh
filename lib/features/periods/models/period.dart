import '../../../core/utils/date_formatter.dart';

enum PeriodStatus { active, completed }

class Period {
  const Period({
    this.id,
    required this.startDate,
    required this.expectedEndDate,
    required this.initialBalance,
    this.expectedIncome,
    this.status = PeriodStatus.active,
    required this.createdAt,
  });

  factory Period.fromMap(Map<String, Object?> map) => Period(
        id: map['id'] as int,
        startDate: DateFormatter.dariDatabase(map['start_date'] as String),
        expectedEndDate:
            DateFormatter.dariDatabase(map['expected_end_date'] as String),
        initialBalance: map['initial_balance'] as int,
        expectedIncome: map['expected_income'] as int?,
        status: PeriodStatus.values.byName(map['status'] as String),
        createdAt: DateTime.parse(map['created_at'] as String),
      );

  final int? id;
  final DateTime startDate;
  final DateTime expectedEndDate;
  final int initialBalance;
  final int? expectedIncome;
  final PeriodStatus status;
  final DateTime createdAt;

  /// Hari dari [today] sampai sebelum tanggal kiriman, hari ini ikut dihitung.
  /// Nol berarti kiriman hari ini, negatif berarti tanggalnya sudah lewat.
  int daysLeft(DateTime today) {
    // Lewat UTC supaya jam tidak mempengaruhi selisih hari.
    final end = DateTime.utc(
      expectedEndDate.year,
      expectedEndDate.month,
      expectedEndDate.day,
    );
    return end
        .difference(DateTime.utc(today.year, today.month, today.day))
        .inDays;
  }

  /// Hari yang sudah berjalan, hari mulai dan [today] ikut dihitung.
  int daysElapsed(DateTime today) {
    final start = DateTime.utc(startDate.year, startDate.month, startDate.day);
    return DateTime.utc(today.year, today.month, today.day)
            .difference(start)
            .inDays +
        1;
  }

  Map<String, Object?> toMap() => {
        'id': ?id,
        'start_date': DateFormatter.keDatabase(startDate),
        'expected_end_date': DateFormatter.keDatabase(expectedEndDate),
        'initial_balance': initialBalance,
        'expected_income': expectedIncome,
        'status': status.name,
        'created_at': createdAt.toIso8601String(),
      };
}
