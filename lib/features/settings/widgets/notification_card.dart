import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/widgets/custom_card.dart';
import '../../notifications/services/notification_plan.dart';
import '../../notifications/services/notification_prefs.dart';
import '../../notifications/services/notification_service.dart';

/// Sakelar pengingat tagihan dan pengingat catat.
class NotificationCard extends StatefulWidget {
  const NotificationCard({super.key});

  @override
  State<NotificationCard> createState() => _NotificationCardState();
}

class _NotificationCardState extends State<NotificationCard> {
  bool _bills = false;
  bool _daily = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final bills = await NotificationPrefs.get(NotificationPrefs.billKey);
    final daily = await NotificationPrefs.get(NotificationPrefs.dailyKey);
    if (!mounted) return;
    setState(() {
      _bills = bills;
      _daily = daily;
    });
  }

  void _show(String message) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(message)));

  /// False kalau izin ditolak atau bukan Android.
  Future<bool> _allowed() async {
    try {
      final allowed = await NotificationService.instance.requestPermission();
      if (!allowed && mounted) {
        _show('Izinkan notifikasi DompetKos di pengaturan HP.');
      }
      return allowed;
    } on MissingPluginException {
      if (mounted) _show('Fitur ini hanya tersedia di Android.');
      return false;
    }
  }

  Future<void> _toggle(String key, bool value) async {
    if (value && !await _allowed()) return;
    await NotificationPrefs.set(key, value);
    await _load();
    await NotificationService.instance.sync();
  }

  Future<void> _test() async {
    if (!await _allowed()) return;
    await NotificationService.instance.test();
  }

  @override
  Widget build(BuildContext context) {
    return CustomCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          SwitchListTile(
            value: _bills,
            onChanged: (value) => _toggle(NotificationPrefs.billKey, value),
            title: const Text('Pengingat tagihan'),
            subtitle: const Text('H-1 dan hari jatuh tempo, pukul $billHour.00'),
          ),
          SwitchListTile(
            value: _daily,
            onChanged: (value) => _toggle(NotificationPrefs.dailyKey, value),
            title: const Text('Pengingat catat'),
            subtitle: const Text('Setiap hari pukul $dailyHour.00'),
          ),
          ListTile(
            leading: const Icon(Icons.notifications_active_outlined),
            title: const Text('Coba notifikasi'),
            onTap: _test,
          ),
        ],
      ),
    );
  }
}
