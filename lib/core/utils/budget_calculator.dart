/// Status keuangan: hijau, kuning, merah.
enum SpendingStatus { safe, warning, danger }

/// Hitungan dana aman, jatah harian, dan peringatan boros. Semua nominal dalam rupiah bulat.
abstract final class BudgetCalculator {
  /// Dana aman = saldo - tagihan belum dibayar. Bisa minus.
  static int safeFunds({required int balance, required int unpaidBills}) =>
      balance - unpaidBills;

  /// Jatah hari ini = (dana aman + belanja harian hari ini) / sisa hari,
  /// dibulatkan ke bawah. Belanja hari ini ditambahkan lagi supaya jatah
  /// tidak menyusut setiap kali belanja. Nol kalau dana aman minus. Di hari
  /// kiriman atau saat kiriman terlambat, pembaginya satu hari.
  static int dailyAllowance({
    required int safeFunds,
    required int spentToday,
    required int daysLeft,
  }) {
    if (safeFunds < 0) return 0;
    return (safeFunds + spentToday) ~/ (daysLeft < 1 ? 1 : daysLeft);
  }

  /// Rata-rata pengeluaran per hari sejak periode mulai.
  static int averageDaily({required int spent, required int daysElapsed}) =>
      spent ~/ (daysElapsed < 1 ? 1 : daysElapsed);

  /// Berapa hari dana aman bertahan dengan laju pengeluaran selama ini.
  /// Null kalau belum ada pengeluaran, jadi belum bisa diprediksi.
  static int? daysMoneyLasts({
    required int safeFunds,
    required int spent,
    required int daysElapsed,
  }) {
    if (spent <= 0) return null;
    if (safeFunds <= 0) return 0;
    // Tidak memakai rata-rata yang sudah dibulatkan supaya lebih teliti.
    return safeFunds * (daysElapsed < 1 ? 1 : daysElapsed) ~/ spent;
  }

  /// Merah: dana aman habis, atau uang hanya cukup untuk kurang dari 3/4
  /// sisa hari. Kuning: uang tidak cukup sampai kiriman, atau belanja hari
  /// ini melebihi jatah hari ini. Selain itu hijau.
  static SpendingStatus status({
    required int safeFunds,
    required int spent,
    required int spentToday,
    required int daysElapsed,
    required int daysLeft,
  }) {
    if (safeFunds <= 0) return SpendingStatus.danger;

    final days = daysLeft < 1 ? 1 : daysLeft;
    final lasts = daysMoneyLasts(
      safeFunds: safeFunds,
      spent: spent,
      daysElapsed: daysElapsed,
    );
    if (lasts != null && lasts * 4 < days * 3) return SpendingStatus.danger;

    final todayAllowance = dailyAllowance(
      safeFunds: safeFunds,
      spentToday: spentToday,
      daysLeft: daysLeft,
    );
    if ((lasts != null && lasts < days) || spentToday > todayAllowance) {
      return SpendingStatus.warning;
    }
    return SpendingStatus.safe;
  }
}
