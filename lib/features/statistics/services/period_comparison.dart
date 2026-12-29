/// Membandingkan rata-rata pengeluaran per hari dua periode. Total saja tidak
/// adil karena periode berjalan belum selesai.
class PeriodComparison {
  const PeriodComparison({
    required this.currentExpense,
    required this.currentDays,
    required this.previousExpense,
    required this.previousDays,
  });

  final int currentExpense;
  final int currentDays;
  final int previousExpense;
  final int previousDays;

  int get currentAverage => currentExpense ~/ _atLeastOne(currentDays);

  int get previousAverage => previousExpense ~/ _atLeastOne(previousDays);

  /// Naik (positif) atau turun (negatif) dalam persen. Null kalau periode
  /// lalu tanpa pengeluaran, jadi tidak bisa dibandingkan.
  int? get changePercent {
    if (previousExpense <= 0) return null;
    final current = currentExpense / _atLeastOne(currentDays);
    final previous = previousExpense / _atLeastOne(previousDays);
    return ((current - previous) * 100 / previous).round();
  }

  static int _atLeastOne(int days) => days < 1 ? 1 : days;
}
