import 'package:flutter/material.dart';

import 'app.dart';
import 'core/utils/date_formatter.dart';
import 'features/onboarding/services/onboarding_prefs.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DateFormatter.init();
  final onboardingDone = await OnboardingPrefs.isDone();
  runApp(DompetKosApp(showOnboarding: !onboardingDone));
}
