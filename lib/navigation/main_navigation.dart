import 'package:flutter/material.dart';

import '../core/constants/app_colors.dart';
import '../features/bills/screens/bills_screen.dart';
import '../features/dashboard/screens/dashboard_screen.dart';
import '../features/history/screens/history_screen.dart';
import '../features/settings/screens/settings_screen.dart';
import '../features/statistics/screens/statistics_screen.dart';

/// Kerangka utama dengan navigasi bawah 5 menu.
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation>
    with SingleTickerProviderStateMixin {
  static const _screens = [
    DashboardScreen(),
    HistoryScreen(),
    StatisticsScreen(),
    BillsScreen(),
    SettingsScreen(),
  ];

  late final _fade = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 200),
    value: 1,
  );
  int _index = 0;

  void _select(int index) {
    if (index == _index) return;
    setState(() => _index = index);
    _fade.forward(from: 0);
  }

  @override
  void dispose() {
    _fade.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Tombol kembali dari menu lain balik ke Beranda dulu, baru keluar.
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _select(0);
      },
      child: Scaffold(
        // IndexedStack menjaga posisi gulir tiap halaman saat berpindah.
        body: FadeTransition(
          opacity: _fade,
          child: IndexedStack(index: _index, children: _screens),
        ),
        bottomNavigationBar: _BottomBar(index: _index, onSelected: _select),
      ),
    );
  }
}

/// Menu bawah berupa tulisan saja, yang terpilih diberi latar pil.
class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.index, required this.onSelected});

  static const _labels = [
    'Beranda',
    'Riwayat',
    'Statistik',
    'Tagihan',
    'Atur',
  ];

  final int index;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    // Lima label tidak muat di layar sempit kalau ikut membesar.
    return MediaQuery.withNoTextScaling(
      child: Material(
        color: AppColors.surface,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
            child: Row(
              children: [
                for (var i = 0; i < _labels.length; i++)
                  Expanded(child: _item(i)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _item(int i) {
    final selected = i == index;
    return Semantics(
      button: true,
      selected: selected,
      child: InkWell(
        key: ValueKey('menu-${_labels[i]}'),
        customBorder: const StadiumBorder(),
        onTap: () => onSelected(i),
        child: Container(
          height: 40,
          alignment: Alignment.center,
          decoration: ShapeDecoration(
            color: selected ? AppColors.soft : null,
            shape: const StadiumBorder(),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              _labels[i],
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                color: selected ? AppColors.primary : AppColors.textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
