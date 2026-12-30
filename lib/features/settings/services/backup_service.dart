import 'dart:convert';

import '../../../core/database/database_helper.dart';
import '../../../core/database/database_tables.dart';
import '../../../core/models/transaction_type.dart';
import '../../bills/models/bill.dart';
import '../../debts/models/debt.dart';
import '../../onboarding/models/app_user.dart';
import '../../periods/models/period.dart';
import '../../savings/models/savings_goal.dart';
import '../../transactions/models/category_model.dart';
import '../../transactions/models/transaction_model.dart';

/// Isi file cadangan yang sudah lolos pemeriksaan.
class BackupData {
  const BackupData({required this.exportedAt, required this.tables});

  final DateTime exportedAt;
  final Map<String, List<Map<String, Object?>>> tables;

  int get transactionCount => tables[Tables.transactions]!.length;
}

/// Cadangan seluruh database dalam bentuk JSON.
class BackupService {
  BackupService(this._helper);

  static const appId = 'dompetkos';
  static const formatVersion = 1;

  /// Urutan isi ulang: tabel yang dirujuk lebih dulu.
  static const _tables = [
    Tables.users,
    Tables.periods,
    Tables.categories,
    Tables.bills,
    Tables.transactions,
    Tables.savingsGoals,
    Tables.debts,
  ];

  final DatabaseHelper _helper;

  /// [now] hanya diisi saat testing.
  Future<String> export({DateTime? now}) async {
    final db = await _helper.database;
    // Satu transaksi supaya semua tabel dari keadaan yang sama.
    final tables = await db.transaction((txn) async {
      return {
        for (final table in _tables)
          table: await txn.query(table, orderBy: 'id'),
      };
    });

    return const JsonEncoder.withIndent('  ').convert({
      'app': appId,
      'version': formatVersion,
      'exported_at': (now ?? DateTime.now()).toIso8601String(),
      'tables': tables,
    });
  }

  /// Memeriksa isi file tanpa menyentuh database. Melempar [FormatException]
  /// kalau bukan cadangan DompetKos atau isinya rusak.
  BackupData parse(String text) {
    try {
      final root = jsonDecode(text) as Map<String, dynamic>;
      if (root['app'] != appId || root['version'] != formatVersion) {
        throw const FormatException('Bukan cadangan DompetKos');
      }
      final source = root['tables'] as Map<String, dynamic>;
      final tables = {
        for (final table in _tables)
          table: [
            // Cadangan lama belum punya tabel utang.
            for (final row in (source[table] ??
                (table == Tables.debts ? const <Object>[] : null)) as List)
              Map<String, Object?>.from(row as Map),
          ],
      };

      // Dibaca lewat model supaya tipe yang salah ketahuan sebelum disimpan.
      tables[Tables.users]!.forEach(AppUser.fromMap);
      tables[Tables.bills]!.forEach(Bill.fromMap);
      tables[Tables.savingsGoals]!.forEach(SavingsGoal.fromMap);
      tables[Tables.debts]!.forEach(Debt.fromMap);
      tables[Tables.transactions]!.forEach(TransactionModel.fromMap);
      final periods = tables[Tables.periods]!.map(Period.fromMap).toList();
      final categories =
          tables[Tables.categories]!.map(CategoryModel.fromMap).toList();

      if (periods.where((p) => p.status == PeriodStatus.active).length != 1) {
        throw const FormatException('Periode aktif tidak ada');
      }
      // Dibutuhkan saat membayar tagihan.
      if (!categories.any(
        (c) => c.name == 'Tagihan' && c.type == TransactionType.expense,
      )) {
        throw const FormatException('Kategori bawaan tidak lengkap');
      }

      return BackupData(
        exportedAt: DateTime.parse(root['exported_at'] as String),
        tables: tables,
      );
    } on FormatException {
      rethrow;
    } catch (_) {
      // Tipe data atau struktur yang tidak cocok.
      throw const FormatException('File cadangan rusak');
    }
  }

  /// Mengganti seluruh data. Kalau ada satu baris yang ditolak database,
  /// semuanya dibatalkan dan data lama tetap utuh.
  Future<void> restore(BackupData data) async {
    final db = await _helper.database;
    await db.transaction((txn) async {
      for (final table in _tables.reversed) {
        await txn.delete(table);
      }
      for (final table in _tables) {
        for (final row in data.tables[table]!) {
          await txn.insert(table, row);
        }
      }
    });
  }
}
