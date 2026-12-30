import 'package:flutter/material.dart' show DateUtils;
import 'package:flutter/services.dart';

import '../../../core/database/database_helper.dart';
import '../../bills/models/bill.dart';
import '../../bills/repositories/bill_repository.dart';
import '../../periods/repositories/period_repository.dart';
import '../../transactions/repositories/transaction_repository.dart';
import 'notification_plan.dart';
import 'notification_prefs.dart';

/// Menghitung ulang jadwal dari database lalu mengirimnya ke Android.
class NotificationService {
  NotificationService(DatabaseHelper helper)
      : _periods = PeriodRepository(helper),
        _bills = BillRepository(helper),
        _transactions = TransactionRepository(helper);

  static final instance = NotificationService(DatabaseHelper.instance);

  static const _channel = MethodChannel('dompetkos/notifications');

  final PeriodRepository _periods;
  final BillRepository _bills;
  final TransactionRepository _transactions;

  Future<void> _last = Future.value();

  /// Dijalankan berurutan supaya jadwal terbaru yang menang. Kegagalan
  /// diabaikan agar tidak mengganggu pencatatan.
  Future<void> sync() => _last = _last.then((_) => _sync()).catchError((_) {});

  Future<bool> requestPermission() async =>
      await _channel.invokeMethod<bool>('requestPermission') ?? false;

  Future<void> test() => _channel.invokeMethod<void>('test');

  Future<void> _sync() async {
    final now = DateTime.now();
    final period = await _periods.getActive();
    var plan = <PlannedNotification>[];
    // Tanpa periode aktif (misalnya data dihapus) semua jadwal dibatalkan.
    if (period != null) {
      final bills = <Bill>[...await _bills.getByPeriod(period.id!)];
      final transactions = await _transactions.getByPeriod(period.id!);
      plan = planNotifications(
        now: now,
        bills: bills,
        recordedToday:
            transactions.any((t) => DateUtils.isSameDay(t.date, now)),
        billReminder: await NotificationPrefs.get(NotificationPrefs.billKey),
        dailyReminder: await NotificationPrefs.get(NotificationPrefs.dailyKey),
      );
    }
    await _channel.invokeMethod<void>('schedule', {
      'items': [for (final item in plan) item.toMap()],
    });
  }
}
