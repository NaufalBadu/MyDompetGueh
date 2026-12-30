import 'package:flutter_mydompet/core/utils/budget_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  int jatah(int dana, int hari, {int today = 0}) =>
      BudgetCalculator.dailyAllowance(
        safeFunds: dana,
        spentToday: today,
        daysLeft: hari,
      );

  test('dana aman adalah saldo dikurangi tagihan', () {
    expect(
      BudgetCalculator.safeFunds(balance: 1500000, unpaidBills: 500000),
      1000000,
    );
  });

  test('dana aman bisa minus', () {
    expect(
      BudgetCalculator.safeFunds(balance: 300000, unpaidBills: 500000),
      -200000,
    );
  });

  test('jatah harian dibulatkan ke bawah', () {
    expect(jatah(1000000, 31), 32258);
  });

  test('jatah nol kalau dana habis atau minus', () {
    expect(jatah(0, 10), 0);
    expect(jatah(-200000, 10), 0);
  });

  test('hari terakhir, hari kiriman, dan kiriman terlambat', () {
    expect(jatah(75000, 1), 75000);
    expect(jatah(75000, 0), 75000);
    expect(jatah(75000, -3), 75000);
  });

  test('jatah tidak menyusut setelah belanja hari ini', () {
    expect(jatah(600000, 20), 30000);
    expect(jatah(570000, 20, today: 30000), 30000);
    // Dana habis dipakai hari ini, dan dana yang sudah minus.
    expect(jatah(0, 1, today: 50000), 50000);
    expect(jatah(-10000, 5, today: 50000), 0);
  });

  test('rata-rata dan prediksi uang bertahan', () {
    expect(BudgetCalculator.averageDaily(spent: 100000, daysElapsed: 4), 25000);
    int? lasts(int dana, int spent) => BudgetCalculator.daysMoneyLasts(
          safeFunds: dana,
          spent: spent,
          daysElapsed: 4,
        );

    expect(lasts(500000, 100000), 20);
    expect(lasts(500000, 0), isNull);
    expect(lasts(-1000, 100000), 0);
  });

  test('status berubah hijau, kuning, merah', () {
    SpendingStatus status(int dana, {int spent = 100000, int today = 0}) =>
        BudgetCalculator.status(
          safeFunds: dana,
          spent: spent,
          spentToday: today,
          daysElapsed: 4,
          daysLeft: 20,
        );

    // Rata-rata 25.000, butuh 500.000 untuk 20 hari.
    expect(status(500000), SpendingStatus.safe);
    expect(status(400000), SpendingStatus.warning);
    expect(status(300000), SpendingStatus.danger);
    expect(status(0), SpendingStatus.danger);
    // Uang cukup, tetapi belanja hari ini lewat jatah.
    expect(status(2000000, spent: 150000, today: 150000), SpendingStatus.warning);
  });
}
