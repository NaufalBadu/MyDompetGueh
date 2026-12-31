import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/widgets/custom_card.dart';
import '../../../core/widgets/pill_button.dart';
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
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          _row(
            'Pengingat tagihan',
            'H-1 dan hari jatuh tempo, pukul $billHour.00',
            NotificationPrefs.billKey,
            _bills,
          ),
          _row(
            'Pengingat catat',
            'Setiap hari pukul $dailyHour.00',
            NotificationPrefs.dailyKey,
            _daily,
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

  Widget _row(String title, String subtitle, String key, bool value) =>
      ListTile(
        onTap: () => _toggle(key, !value),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: PillButton(
          label: value ? 'Aktif' : 'Mati',
          filled: value,
          onPressed: () => _toggle(key, !value),
        ),
      );
}
