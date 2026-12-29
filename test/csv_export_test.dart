import 'package:flutter_mydompet/core/models/transaction_type.dart';
import 'package:flutter_mydompet/features/settings/services/csv_export.dart';
import 'package:flutter_mydompet/features/transactions/models/transaction_model.dart';
import 'package:flutter_test/flutter_test.dart';

TransactionModel trx(int day, int amount, String? note) => TransactionModel(
      id: '$day',
      periodId: 1,
      categoryId: 1,
      type: TransactionType.expense,
      amount: amount,
      date: DateTime(2026, 12, day),
      note: note,
      createdAt: DateTime(2026, 12, day),
      updatedAt: DateTime(2026, 12, day),
    );

void main() {
  String csv(List<TransactionModel> list) =>
      transactionsToCsv(list, categoryName: (_) => 'Makan & Minum');

  test('judul kolom dan urutan tanggal', () {
    final lines = csv([trx(29, 25000, null), trx(28, 10000, 'sarapan')])
        .split('\r\n');

    expect(lines[0], '\uFEFFTanggal;Jenis;Kategori;Nominal;Catatan');
    expect(lines[1], '2026-12-28;Pengeluaran;Makan & Minum;10000;sarapan');
    expect(lines[2], '2026-12-29;Pengeluaran;Makan & Minum;25000;');
  });

  test('catatan dengan pemisah, kutip, dan rumus tetap aman', () {
    expect(csv([trx(1, 1, 'nasi; es "teh"')]), contains('"nasi; es ""teh"""'));
    expect(csv([trx(1, 1, '=1+1')]), contains(";'=1+1\r\n"));
  });
}
