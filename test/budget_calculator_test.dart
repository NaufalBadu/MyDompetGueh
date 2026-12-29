import 'package:flutter_mydompet/core/utils/budget_calculator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  int jatah(int dana, int hari) =>
      BudgetCalculator.dailyAllowance(safeFunds: dana, daysLeft: hari);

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
}
