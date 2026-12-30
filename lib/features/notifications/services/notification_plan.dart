import 'package:flutter/material.dart' show DateUtils;

import '../../../core/utils/currency_formatter.dart';
import '../../bills/models/bill.dart';

/// Satu notifikasi terjadwal.
class PlannedNotification {
  const PlannedNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.at,
  });

  final int id;
  final String title;
  final String body;
  final DateTime at;

  Map<String, Object> toMap() => {
        'id': id,
        'title': title,
        'body': body,
        'at': at.millisecondsSinceEpoch,
      };
}

const billHour = 9;
const dailyHour = 20;
const dailyDays = 30;

/// Tagihan belum dibayar diingatkan sehari sebelum dan pada hari jatuh tempo.
/// Pengingat catat dijadwalkan [dailyDays] hari ke depan; hari ini dilewati
/// kalau sudah ada catatan. Waktu yang sudah lewat tidak dijadwalkan.
List<PlannedNotification> planNotifications({
  required DateTime now,
  required List<Bill> bills,
  required bool recordedToday,
  required bool billReminder,
  required bool dailyReminder,
}) {
  final today = DateUtils.dateOnly(now);
  DateTime at(DateTime date, int hour) =>
      DateTime(date.year, date.month, date.day, hour);

  return [
    if (billReminder)
      for (final bill in bills)
        if (bill.status == BillStatus.unpaid)
          for (final (offset, label) in const [(1, 'besok'), (0, 'hari ini')])
            PlannedNotification(
              // Angka 1 sampai 999 dipakai notifikasi lain.
              id: 1000 + bill.id! * 2 + offset,
              title: 'Tagihan jatuh tempo $label',
              body: '${bill.name} ${CurrencyFormatter.format(bill.amount)}',
              at: at(DateUtils.addDaysToDate(bill.dueDate, -offset), billHour),
            ),
    if (dailyReminder)
      for (var i = recordedToday ? 1 : 0; i < dailyDays; i++)
        PlannedNotification(
          id: 1 + i,
          title: 'Sudah catat pengeluaran?',
          body: 'Catat sekarang supaya jatah harianmu tetap akurat.',
          at: at(DateUtils.addDaysToDate(today, i), dailyHour),
        ),
  ].where((n) => n.at.isAfter(now)).toList();
}
