import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/app_settings.dart';
import 'database_service.dart';
import 'medicine_store.dart';

/// Holds app settings in memory and notifies screens when they change.
class SettingsStore extends ChangeNotifier {
  SettingsStore._();
  static final SettingsStore instance = SettingsStore._();

  AppSettings _settings = const AppSettings();
  AppSettings get settings => _settings;

  Future<void> load() async {
    _settings = await DatabaseService.instance.getSettings();
    notifyListeners();
  }

  Future<void> save(AppSettings settings) async {
    await DatabaseService.instance.saveSettings(settings);
    _settings = settings;
    notifyListeners();
    unawaited(MedicineStore.instance.rescheduleReminders());
  }
}
