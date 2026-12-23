import 'package:flutter/widgets.dart' show IconData;
import 'package:intl/intl.dart';

import '../services/settings_store.dart';
import '../theme/app_icons.dart';
import 'medicine.dart';

/// Display text and icons, kept out of the stored data.
extension MedicineLabels on Medicine {
  String get typeLabel => _capitalize(type.name);
  String get categoryLabel => _capitalize(category.name);

  String get quantityLabel => quantity == quantity.roundToDouble()
      ? quantity.toStringAsFixed(0)
      : '$quantity';

  String get unitLabel {
    if (unit == DoseUnit.ml) return 'ml';
    if (unit == DoseUnit.drops) return quantity == 1 ? 'drop' : 'drops';
    return quantity == 1 ? unit.name : '${unit.name}s';
  }

  /// "1 capsule", "5 ml"
  String get dose => '$quantityLabel $unitLabel';

  String get frequencyLabel => switch (schedule.kind) {
        ScheduleKind.daily => 'Daily',
        ScheduleKind.weekdays => 'Selected days',
        ScheduleKind.everyXDays => 'Every ${schedule.interval} days',
        ScheduleKind.everyXHours => 'Every ${schedule.interval} hours',
        ScheduleKind.once => 'Once',
      };

  String get frequencyHint {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return switch (schedule.kind) {
      ScheduleKind.weekdays => (schedule.weekdays.toList()..sort())
          .map((d) => names[d - 1])
          .join(', '),
      ScheduleKind.daily => schedule.times.length == 1
          ? 'Once a day'
          : '${schedule.times.length} times a day',
      ScheduleKind.everyXHours => 'Around the clock',
      ScheduleKind.everyXDays => 'Repeating',
      ScheduleKind.once => 'One time only',
    };
  }

  IconData get icon => switch (type) {
        MedicineType.syrup || MedicineType.drops => AppIcons.droplet,
        MedicineType.softgel => AppIcons.sun,
        _ => AppIcons.pill,
      };

  /// Next dose from [now], looking up to a year ahead.
  DateTime? nextDose(DateTime now) {
    for (var i = 0; i <= 366; i++) {
      for (final at in dosesOn(DateTime(now.year, now.month, now.day + i))) {
        if (!at.isBefore(now)) return at;
      }
    }
    return null;
  }

  String nextDoseLabel(DateTime now, {bool? use24Hour}) {
    final next = nextDose(now);
    if (next == null) return 'No upcoming dose';
    final today = next.day == now.day &&
        next.month == now.month &&
        next.year == now.year;
    final is24 = use24Hour ?? SettingsStore.instance.settings.use24Hour;
    final timePattern = is24 ? 'HH:mm' : 'h:mm a';
    return 'Next: ${DateFormat(today ? timePattern : 'EEE $timePattern').format(next)}';
  }
}

String timeLabel(DateTime at, {bool? use24Hour}) {
  final is24 = use24Hour ?? SettingsStore.instance.settings.use24Hour;
  return DateFormat(is24 ? 'HH:mm' : 'hh:mm a').format(at);
}

String _capitalize(String s) => '${s[0].toUpperCase()}${s.substring(1)}';