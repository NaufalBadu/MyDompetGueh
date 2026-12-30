import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'features/onboarding/screens/onboarding_screen.dart';
import 'features/onboarding/screens/setup_screen.dart';
import 'navigation/main_navigation.dart';

class DompetKosApp extends StatefulWidget {
  const DompetKosApp({
    super.key,
    required this.showOnboarding,
    this.showSetup = false,
  });

  final bool showOnboarding;

  /// True kalau belum ada periode aktif.
  final bool showSetup;

  @override
  State<DompetKosApp> createState() => _DompetKosAppState();
}

class _DompetKosAppState extends State<DompetKosApp> {
  @override
  void initState() {
    super.initState();
    ThemeController.isDark.addListener(_onThemeChanged);
  }

  @override
  void dispose() {
    ThemeController.isDark.removeListener(_onThemeChanged);
    super.dispose();
  }

  /// Warna dibaca langsung dari AppColors, jadi semua widget digambar ulang.
  /// Halaman yang sedang terbuka dan isinya tetap dipertahankan.
  void _onThemeChanged() {
    void rebuild(Element element) {
      element.markNeedsBuild();
      element.visitChildren(rebuild);
    }

    setState(() {});
    (context as Element).visitChildren(rebuild);
  }

  @override
  Widget build(BuildContext context) {
    final showSetup = widget.showSetup;
    final showOnboarding = widget.showOnboarding;
    final Widget start = showSetup
        ? const SetupScreen(nextPage: MainNavigation())
        : const MainNavigation();

    return MaterialApp(
      title: 'DompetKos',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.current,
      // Tanpa peralihan, supaya warna tema dan AppColors berganti bersamaan.
      themeAnimationDuration: Duration.zero,
      // Huruf sistem diikuti sampai 1,5 kali supaya tata letak tidak rusak.
      builder: (context, child) => MediaQuery.withClampedTextScaling(
        maxScaleFactor: 1.5,
        child: child!,
      ),
      locale: const Locale('id', 'ID'),
      supportedLocales: const [Locale('id', 'ID')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: showOnboarding ? OnboardingScreen(nextPage: start) : start,
    );
  }
}
