import 'package:sqflite/sqflite.dart';

import 'database_tables.dart';

/// Perubahan struktur database per versi. Versi lama jangan diubah,
/// tambahkan versi baru supaya data pengguna tidak hilang.
abstract final class DatabaseMigrations {
  static const latestVersion = 3;

  static Future<void> migrate(Database db, int from, int to) async {
    for (var version = from + 1; version <= to; version++) {
      switch (version) {
        case 1:
          await _v1(db);
        case 2:
          await _v2(db);
        case 3:
          await _v3(db);
      }
    }
  }

  /// Batas pengeluaran per periode. Null berarti tanpa batas.
  static Future<void> _v2(Database db) async {
    await db.execute(
      'ALTER TABLE ${Tables.categories} ADD COLUMN budget_limit INTEGER',
    );
  }

  /// Utang dan piutang dengan teman. Tidak terikat periode.
  static Future<void> _v3(Database db) async {
    await db.execute('''
      CREATE TABLE ${Tables.debts} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        friend_name TEXT NOT NULL,
        amount INTEGER NOT NULL CHECK (amount > 0),
        direction TEXT NOT NULL CHECK (direction IN ('owedToMe', 'iOwe')),
        note TEXT,
        date TEXT NOT NULL,
        paid_at TEXT
      )
    ''');
  }

  static Future<void> _v1(Database db) async {
    await db.execute('''
      CREATE TABLE ${Tables.users} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ${Tables.periods} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        start_date TEXT NOT NULL,
        expected_end_date TEXT NOT NULL,
        initial_balance INTEGER NOT NULL,
        expected_income INTEGER,
        status TEXT NOT NULL CHECK (status IN ('active', 'completed')),
        created_at TEXT NOT NULL
      )
    ''');

    // Hanya boleh ada satu periode aktif.
    await db.execute('''
      CREATE UNIQUE INDEX idx_periods_active
      ON ${Tables.periods} (status) WHERE status = 'active'
    ''');

    await db.execute('''
      CREATE TABLE ${Tables.categories} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        icon TEXT NOT NULL,
        color TEXT NOT NULL,
        type TEXT NOT NULL CHECK (type IN ('income', 'expense')),
        is_default INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE ${Tables.bills} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        period_id INTEGER NOT NULL REFERENCES ${Tables.periods} (id),
        name TEXT NOT NULL,
        amount INTEGER NOT NULL CHECK (amount > 0),
        due_date TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'unpaid'
          CHECK (status IN ('unpaid', 'paid')),
        paid_at TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE ${Tables.transactions} (
        id TEXT PRIMARY KEY,
        period_id INTEGER NOT NULL REFERENCES ${Tables.periods} (id),
        category_id INTEGER NOT NULL REFERENCES ${Tables.categories} (id),
        bill_id INTEGER REFERENCES ${Tables.bills} (id),
        type TEXT NOT NULL CHECK (type IN ('income', 'expense')),
        amount INTEGER NOT NULL CHECK (amount > 0),
        date TEXT NOT NULL,
        note TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL
      )
    ''');

    // Satu tagihan tidak bisa dibayar dua kali.
    await db.execute('''
      CREATE UNIQUE INDEX idx_transactions_bill
      ON ${Tables.transactions} (bill_id) WHERE bill_id IS NOT NULL
    ''');
    await db.execute('''
      CREATE INDEX idx_transactions_period_date
      ON ${Tables.transactions} (period_id, date)
    ''');

    await db.execute('''
      CREATE TABLE ${Tables.savingsGoals} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        target_amount INTEGER NOT NULL CHECK (target_amount > 0),
        saved_amount INTEGER NOT NULL DEFAULT 0,
        target_date TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    await seedCategories(db);
  }

  /// Dipakai juga setelah seluruh data dihapus.
  static Future<void> seedCategories(DatabaseExecutor db) async {
    // nama, ikon, warna, jenis
    const defaults = [
      ['Makan & Minum', 'restaurant', '#62D99B', 'expense'],
      ['Transportasi', 'directions_bus', '#5BC0EB', 'expense'],
      ['Kebutuhan Kos', 'home', '#E5B95C', 'expense'],
      ['Kuliah', 'school', '#9B8CFF', 'expense'],
      ['Kuota & Internet', 'wifi', '#4ECDC4', 'expense'],
      ['Hiburan', 'movie', '#F28FB0', 'expense'],
      ['Tagihan', 'receipt_long', '#E56B6F', 'expense'],
      ['Lainnya', 'more_horiz', '#A6B5AA', 'expense'],
      ['Uang Saku', 'payments', '#62D99B', 'income'],
      ['Gaji / Freelance', 'work', '#5BC0EB', 'income'],
      ['Lainnya', 'more_horiz', '#A6B5AA', 'income'],
    ];

    for (final [name, icon, color, type] in defaults) {
      await db.insert(Tables.categories, {
        'name': name,
        'icon': icon,
        'color': color,
        'type': type,
        'is_default': 1,
      });
    }
  }
}
