import '../../../core/database/database_helper.dart';
import '../../../core/database/database_tables.dart';
import '../models/period.dart';

class PeriodRepository {
  PeriodRepository(this._helper);

  final DatabaseHelper _helper;

  Future<int> insert(Period period) async {
    final db = await _helper.database;
    return db.insert(Tables.periods, period.toMap());
  }

  Future<Period?> getActive() async {
    final db = await _helper.database;
    final rows = await db.query(
      Tables.periods,
      where: 'status = ?',
      whereArgs: [PeriodStatus.active.name],
      limit: 1,
    );
    return rows.isEmpty ? null : Period.fromMap(rows.first);
  }

  /// Terbaru lebih dulu.
  Future<List<Period>> getAll() async {
    final db = await _helper.database;
    final rows = await db.query(Tables.periods, orderBy: 'start_date DESC');
    return rows.map(Period.fromMap).toList();
  }
}
