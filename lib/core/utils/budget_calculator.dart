/// Hitungan dana aman dan jatah harian. Semua nominal dalam rupiah bulat.
abstract final class BudgetCalculator {
  /// Dana aman = saldo - tagihan belum dibayar. Bisa minus.
  static int safeFunds({required int balance, required int unpaidBills}) =>
      balance - unpaidBills;

  /// Jatah harian = dana aman / sisa hari, dibulatkan ke bawah.
  /// Nol kalau dana aman habis atau minus. Di hari kiriman atau saat
  /// kiriman terlambat, seluruh dana aman jadi jatah hari ini.
  static int dailyAllowance({required int safeFunds, required int daysLeft}) {
    if (safeFunds <= 0) return 0;
    return safeFunds ~/ (daysLeft < 1 ? 1 : daysLeft);
  }
}
