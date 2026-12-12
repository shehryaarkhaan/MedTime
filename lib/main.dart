import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'router/app_router.dart';
import 'services/medicine_store.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await MedicineStore.instance.load();
  runApp(const MedTimeApp());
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
      builder: (context, child) => ColoredBox(
        color: const Color(0xFFF4F7F7),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: child,
          ),
        ),
      ),
    );
  }
}