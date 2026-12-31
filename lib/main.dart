import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'core/database/database_helper.dart';
import 'core/theme/theme_controller.dart';
import 'core/database/web_database_stub.dart'
    if (dart.library.js_interop) 'core/database/web_database_web.dart';
import 'core/utils/date_formatter.dart';
import 'features/bills/providers/bill_provider.dart';
import 'features/notifications/services/notification_service.dart';
import 'features/onboarding/services/onboarding_prefs.dart';
import 'features/online/services/auto_backup.dart';
import 'features/onboarding/services/setup_service.dart';
import 'features/transactions/providers/transaction_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  useWebDatabase();
  await DateFormatter.init();
  await ThemeController.load();
  final onboardingDone = await OnboardingPrefs.isDone();
  final setupNeeded = await SetupService(DatabaseHelper.instance).isNeeded();
  final notifications = NotificationService.instance;
  final backup = AutoBackup.instance;
  // Dikirim saat aplikasi ditinggalkan, dan dicoba lagi saat dibuka.
  AppLifecycleListener(onHide: backup.run, onResume: backup.run);
  backup.schedule();
  runApp(
    // Di atas MaterialApp supaya terbaca juga oleh halaman yang di-push.
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          // Setiap data berubah, jadwal notifikasi disusun ulang.
          create: (_) => TransactionProvider(DatabaseHelper.instance)
            ..addListener(notifications.sync)
            ..addListener(backup.schedule),
        ),
        ChangeNotifierProvider(
          create: (_) => BillProvider(DatabaseHelper.instance)
            ..addListener(notifications.sync)
            ..addListener(backup.schedule),
        ),
      ],
      child: DompetKosApp(
        showOnboarding: !onboardingDone,
        showSetup: setupNeeded,
      ),
    ),
  );
}
