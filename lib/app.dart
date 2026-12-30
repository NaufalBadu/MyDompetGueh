import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'core/theme/app_theme.dart';
import 'features/onboarding/screens/onboarding_screen.dart';
import 'features/onboarding/screens/setup_screen.dart';
import 'navigation/main_navigation.dart';

class DompetKosApp extends StatelessWidget {
  const DompetKosApp({
    super.key,
    required this.showOnboarding,
    this.showSetup = false,
  });

  final bool showOnboarding;

  /// True kalau belum ada periode aktif.
  final bool showSetup;

  @override
  Widget build(BuildContext context) {
    final Widget start = showSetup
        ? const SetupScreen(nextPage: MainNavigation())
        : const MainNavigation();

    return MaterialApp(
      title: 'DompetKos',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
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
