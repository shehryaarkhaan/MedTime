import 'dart:isolate';
import 'dart:ui';

import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/app_settings.dart';
import '../models/dose.dart';
import '../models/medicine.dart';
import '../models/medicine_labels.dart';
import 'database_service.dart';

const _takenAction = 'taken';
const _portName = 'medtime_dose_logged';

/// Runs when "Taken" is pressed on a notification, even if the app is closed.
@pragma('vm:entry-point')
Future<void> onNotificationAction(NotificationResponse response) async {
  final parts = response.payload?.split('|');
  if (response.actionId != _takenAction || parts?.length != 2) return;

  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  try {
    await DatabaseService.instance.saveDoseLog(
      DoseLog(
        medicineId: parts![0],
        scheduledAt: DateTime.parse(parts[1]),
        status: DoseStatus.taken,
        loggedAt: DateTime.now(),
      ),
    );
    // Tell the app to refresh, if it is running.
    IsolateNameServer.lookupPortByName(_portName)?.send(null);
  } catch (e) {
    debugPrint('Could not mark as taken: $e');
  }
}

/// Schedules a phone notification for each upcoming dose.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  static const _horizonDays = 30;
  static const _maxPending = 60; // iOS keeps at most 64.

  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;
  bool _askedExactAlarm = false;
  Future<void> _queue = Future.value();

  /// Goes up by one each time a notification is tapped.
  final ValueNotifier<int> tapped = ValueNotifier(0);

  /// Goes up when a dose is marked from a notification.
  final ValueNotifier<int> doseLogged = ValueNotifier(0);

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

  Future<void> init() async {
    tzdata.initializeTimeZones();
    try {
      final zone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(zone.identifier));
    } catch (e) {
      debugPrint('Time zone not found, using UTC: $e');
    }

    final port = ReceivePort();
    IsolateNameServer.removePortNameMapping(_portName);
    IsolateNameServer.registerPortWithName(port.sendPort, _portName);
    port.listen((_) => doseLogged.value++);

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(),
      ),
      onDidReceiveNotificationResponse: (_) => tapped.value++,
      onDidReceiveBackgroundNotificationResponse: onNotificationAction,
    );
    _ready = true;
  }

  Future<void> requestNotificationPermission() async {
    await _android?.requestNotificationsPermission();
  }

  /// Opens Android's "Alarms & reminders" setting, at most once per launch.
  Future<void> requestExactAlarmPermission() async {
    if (_askedExactAlarm) return;
    _askedExactAlarm = true;
    if (await _android?.canScheduleExactNotifications() == false) {
      await _android?.requestExactAlarmsPermission();
    }
  }

  /// Replaces all pending reminders. Calls run one after another.
  Future<void> reschedule(
    List<Medicine> medicines,
    List<DoseLog> logs, {
    AppSettings settings = const AppSettings(),
  }) {
    return _queue = _queue
        .then((_) => _reschedule(medicines, logs, settings))
        .catchError((Object e) => debugPrint('Scheduling failed: $e'));
  }

  Future<void> _reschedule(
    List<Medicine> medicines,
    List<DoseLog> logs,
    AppSettings settings,
  ) async {
    if (!_ready) return;

    for (final pending in await _plugin.pendingNotificationRequests()) {
      await _plugin.cancel(id: pending.id);
    }

    if (!settings.remindersEnabled) return;

    final now = DateTime.now();
    final earliest = now.add(const Duration(seconds: 5));
    final upcoming = <Dose>[];
    for (var i = 0; i < _horizonDays && upcoming.length < _maxPending; i++) {
      final day = DateTime(now.year, now.month, now.day + i);
      upcoming.addAll(
        dosesFor(day, medicines, logs)
            .where((d) => d.log == null && d.at.isAfter(earliest)),
      );
    }

    final exact = await _android?.canScheduleExactNotifications() ?? false;
    final channelId =
        'dose_reminders_${settings.soundEnabled ? 's' : 'm'}_${settings.vibrationEnabled ? 'v' : 'n'}';
    final channelName = [
      'Dose reminders',
      if (!settings.soundEnabled) 'silent',
      if (!settings.vibrationEnabled) 'no vibration',
    ].join(' · ');

    for (final (id, dose) in upcoming.take(_maxPending).indexed) {
      final m = dose.medicine;
      await _plugin.zonedSchedule(
        id: id,
        title: 'Time for ${m.name}',
        body: [m.dose, m.instruction].where((s) => s.isNotEmpty).join(' · '),
        scheduledDate: tz.TZDateTime.from(dose.at, tz.local),
        payload: '${m.id}|${dose.at.toIso8601String()}',
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            channelId,
            channelName,
            channelDescription: 'Reminders to take your medicines',
            importance: Importance.max,
            priority: Priority.high,
            playSound: settings.soundEnabled,
            enableVibration: settings.vibrationEnabled,
            actions: const [AndroidNotificationAction(_takenAction, 'Taken')],
          ),
          iOS: DarwinNotificationDetails(presentSound: settings.soundEnabled),
        ),
        androidScheduleMode: exact
            ? AndroidScheduleMode.exactAllowWhileIdle
            : AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }
}
