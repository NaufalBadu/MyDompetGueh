import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/database/database_helper.dart';
import 'core/utils/date_formatter.dart';
import 'features/bills/providers/bill_provider.dart';
import 'features/onboarding/services/onboarding_prefs.dart';
import 'features/onboarding/services/setup_service.dart';
import 'features/transactions/providers/transaction_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DateFormatter.init();
  final onboardingDone = await OnboardingPrefs.isDone();
  final setupNeeded = await SetupService(DatabaseHelper.instance).isNeeded();
  runApp(
    // Di atas MaterialApp supaya terbaca juga oleh halaman yang di-push.
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => TransactionProvider(DatabaseHelper.instance),
        ),
        ChangeNotifierProvider(
          create: (_) => BillProvider(DatabaseHelper.instance),
        ),
      ],
      child: DompetKosApp(
        showOnboarding: !onboardingDone,
        showSetup: setupNeeded,
      ),
    ),
  );
}
