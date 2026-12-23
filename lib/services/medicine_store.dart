import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/dose.dart';
import '../models/medicine.dart';
import 'database_service.dart';
import 'notification_service.dart';
import 'settings_store.dart';

/// Holds the saved data in memory and tells the screens when it changes.
class MedicineStore extends ChangeNotifier {
  MedicineStore._();
  static final MedicineStore instance = MedicineStore._();

  final _db = DatabaseService.instance;
  final _notifications = NotificationService.instance;

  List<Medicine> _medicines = [];
  List<DoseLog> _logs = [];

  List<Medicine> get medicines => List.unmodifiable(_medicines);
  List<DoseLog> get logs => List.unmodifiable(_logs);

  /// Null when no medicine has this id.
  Medicine? byId(String? id) =>
      _medicines.where((m) => m.id == id).firstOrNull;

  List<Dose> dosesOn(DateTime day) => dosesFor(day, _medicines, _logs);

  /// Unlogged doses that became due in the last 12 hours.
  List<Dose> dueDoses() {
    final now = DateTime.now();
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    return [...dosesOn(yesterday), ...dosesOn(now)]
        .where(
          (d) =>
              d.log == null &&
              !d.at.isAfter(now) &&
              now.difference(d.at) <= const Duration(hours: 12),
        )
        .toList();
  }

  Future<void> load() async {
    _medicines = await _db.getMedicines();
    _logs = await _db.getDoseLogs();
    notifyListeners();
    // Not awaited, so the screens don't wait for scheduling.
    unawaited(rescheduleReminders());
  }

  Future<void> rescheduleReminders() {
    return _notifications.reschedule(
      _medicines,
      _logs,
      settings: SettingsStore.instance.settings,
    );
  }

  /// Asks for permission, then schedules again with what was allowed.
  Future<void> enableReminders({bool exactTime = false}) async {
    try {
      await _notifications.requestNotificationPermission();
      if (exactTime) await _notifications.requestExactAlarmPermission();
      await rescheduleReminders();
    } catch (e) {
      debugPrint('Permission request failed: $e');
    }
  }

  Future<void> save(Medicine medicine) async {
    await _db.saveMedicine(medicine);
    await load();
    unawaited(enableReminders(exactTime: true));
  }

  Future<void> delete(String id) async {
    await _db.deleteMedicine(id);
    await load();
  }

  Future<void> markTaken(Dose dose) async {
    await _db.saveDoseLog(
      DoseLog(
        medicineId: dose.medicine.id,
        scheduledAt: dose.at,
        status: DoseStatus.taken,
        loggedAt: DateTime.now(),
      ),
    );
    await load();
  }

  /// Marks today's earliest unlogged dose as taken.
  /// Returns null if there is nothing left to mark today.
  Future<Dose?> markNextDoseTaken(String medicineId) async {
    final dose = dosesOn(DateTime.now())
        .where((d) => d.medicine.id == medicineId && d.log == null)
        .firstOrNull;
    if (dose != null) await markTaken(dose);
    return dose;
  }
}