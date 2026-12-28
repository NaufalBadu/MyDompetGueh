import 'package:flutter/material.dart';

import 'app.dart';
import 'core/database/database_helper.dart';
import 'core/utils/date_formatter.dart';
import 'features/onboarding/services/onboarding_prefs.dart';
import 'features/onboarding/services/setup_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DateFormatter.init();
  final onboardingDone = await OnboardingPrefs.isDone();
  final setupNeeded = await SetupService(DatabaseHelper.instance).isNeeded();
  runApp(
    DompetKosApp(showOnboarding: !onboardingDone, showSetup: setupNeeded),
  );
}
