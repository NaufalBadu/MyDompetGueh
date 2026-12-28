import '../../../core/database/database_helper.dart';
import '../../periods/models/period.dart';
import '../../periods/repositories/period_repository.dart';
import '../repositories/user_repository.dart';

/// Menyimpan hasil pengaturan awal: nama pengguna dan periode pertama.
class SetupService {
  SetupService(DatabaseHelper helper)
      : _users = UserRepository(helper),
        _periods = PeriodRepository(helper);

  final UserRepository _users;
  final PeriodRepository _periods;

  Future<bool> isNeeded() async => await _periods.getActive() == null;

  Future<void> save({
    required String name,
    required int initialBalance,
    required DateTime startDate,
    required DateTime endDate,
    int? expectedIncome,
  }) async {
    await _users.saveName(name.trim());
    // Jangan membuat periode aktif kedua.
    if (!await isNeeded()) return;

    await _periods.insert(
      Period(
        startDate: startDate,
        expectedEndDate: endDate,
        initialBalance: initialBalance,
        expectedIncome: expectedIncome,
        createdAt: DateTime.now(),
      ),
    );
  }
}
