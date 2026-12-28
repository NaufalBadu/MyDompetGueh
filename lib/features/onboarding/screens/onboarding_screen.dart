import 'package:flutter/material.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_button.dart';
import '../services/onboarding_prefs.dart';

/// Perkenalan 3 halaman, hanya tampil saat pertama kali aplikasi dipakai.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.nextPage});

  /// Halaman yang dibuka setelah onboarding selesai.
  final Widget nextPage;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const _pages = [
    (
      icon: Icons.account_balance_wallet_outlined,
      title: 'Uang kos lebih terarah',
      message: 'Catat pemasukan dan pengeluaran, semuanya tersimpan di HP '
          'kamu tanpa perlu internet.',
    ),
    (
      icon: Icons.today_outlined,
      title: 'Tahu jatah harianmu',
      message: 'DompetKos menghitung berapa yang aman dipakai per hari sampai '
          'kiriman berikutnya.',
    ),
    (
      icon: Icons.notifications_active_outlined,
      title: 'Tagihan tidak terlupa',
      message: 'Uang untuk tagihan disisihkan lebih dulu, dan kamu diingatkan '
          'saat mulai boros.',
    ),
  ];

  final _controller = PageController();
  int _index = 0;
  bool _isFinishing = false;

  bool get _isLast => _index == _pages.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _next() {
    if (_isLast) {
      _finish();
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  Future<void> _finish() async {
    if (_isFinishing) return;
    setState(() => _isFinishing = true);

    await OnboardingPrefs.setDone();
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => widget.nextPage),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _isFinishing ? null : _finish,
                child: const Text('Lewati'),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _controller,
                onPageChanged: (index) => setState(() => _index = index),
                children: [
                  for (final page in _pages)
                    _OnboardingPage(
                      icon: page.icon,
                      title: page.title,
                      message: page.message,
                    ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _pages.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == _index ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _index
                          ? AppColors.primary
                          : AppColors.surface,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: CustomButton(
                label: _isLast ? 'Mulai' : 'Lanjut',
                isLoading: _isFinishing,
                onPressed: _next,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    // Bisa digulir supaya tidak terpotong di layar kecil.
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(32),
              decoration: const BoxDecoration(
                color: AppColors.surface,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 72, color: AppColors.primary),
            ),
            const SizedBox(height: 32),
            Text(title, style: text.titleLarge, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: text.bodyLarge?.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}
