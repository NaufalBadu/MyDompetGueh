import 'package:flutter_mydompet/features/bills/models/bill.dart';
import 'package:flutter_mydompet/features/notifications/services/notification_plan.dart';
import 'package:flutter_test/flutter_test.dart';

Bill bill({BillStatus status = BillStatus.unpaid}) => Bill(
      id: 3,
      periodId: 1,
      name: 'Kos',
      amount: 500000,
      dueDate: DateTime(2027, 1, 5),
      status: status,
    );

List<PlannedNotification> plan({
  DateTime? now,
  List<Bill> bills = const [],
  bool recordedToday = false,
  bool billReminder = false,
  bool dailyReminder = false,
}) =>
    planNotifications(
      now: now ?? DateTime(2026, 12, 30, 8),
      bills: bills,
      recordedToday: recordedToday,
      billReminder: billReminder,
      dailyReminder: dailyReminder,
    );

void main() {
  test('tagihan diingatkan H-1 dan hari H', () {
    final result = plan(bills: [bill()], billReminder: true);

    expect(result.map((n) => n.at), [
      DateTime(2027, 1, 4, 9),
      DateTime(2027, 1, 5, 9),
    ]);
    expect(result.map((n) => n.id).toSet(), hasLength(2));
    expect(result.first.body, 'Kos Rp500.000');
  });

  test('tagihan lunas atau waktu lewat tidak dijadwalkan', () {
    expect(
      plan(bills: [bill(status: BillStatus.paid)], billReminder: true),
      isEmpty,
    );
    expect(
      plan(
        now: DateTime(2027, 1, 4, 10),
        bills: [bill()],
        billReminder: true,
      ),
      hasLength(1),
    );
  });

  test('pengingat catat melewati hari yang sudah dicatat', () {
    expect(plan(dailyReminder: true).first.at, DateTime(2026, 12, 30, 20));
    expect(
      plan(dailyReminder: true, recordedToday: true).first.at,
      DateTime(2026, 12, 31, 20),
    );
  });

  test('pengingat yang dimatikan tidak dijadwalkan', () {
    expect(plan(bills: [bill()]), isEmpty);
  });
}
