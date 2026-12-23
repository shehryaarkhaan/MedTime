import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'router/app_router.dart';
import 'services/medicine_store.dart';
import 'services/notification_service.dart';
import 'services/profile_store.dart';
import 'services/settings_store.dart';
import 'theme/app_theme.dart';
import 'widgets/due_dose_popup.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  try {
    await NotificationService.instance.init();
  } catch (e) {
    // The app should still open if reminders cannot start.
    debugPrint('Notifications unavailable: $e');
  }
  // Refresh the screens when "Taken" is pressed on a notification.
  NotificationService.instance.doseLogged.addListener(
    () => unawaited(MedicineStore.instance.load()),
  );
  try {
    await SettingsStore.instance.load();
  } catch (e) {
    debugPrint('Could not load settings: $e');
  }
  try {
    await MedicineStore.instance.load();
  } catch (e) {
    debugPrint('Could not load medicines: $e');
  }
  try {
    await ProfileStore.instance.load();
  } catch (e) {
    debugPrint('Could not load profile: $e');
  }
  runApp(const MedTimeApp());
  unawaited(MedicineStore.instance.enableReminders());
}

class MedTimeApp extends StatelessWidget {
  const MedTimeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'MedTime',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: appRouter,
      // Mirrors the `max-width: 430px` phone column of the HTML prototype
      // when the app runs on tablets / desktop / web.
      builder: (context, child) => DueDosePopup(
        child: ColoredBox(
          color: const Color(0xFFF4F7F7),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 430),
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}