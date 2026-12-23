import 'package:flutter_test/flutter_test.dart';
import 'package:medtime/models/app_settings.dart';
import 'package:medtime/models/dose.dart';
import 'package:medtime/models/medicine.dart';
import 'package:medtime/models/medicine_labels.dart';
import 'package:medtime/models/user_profile.dart';

Medicine _med({
  required String id,
  required Schedule schedule,
  required DateTime startDate,
  DateTime? endDate,
  double quantity = 1,
  DoseUnit unit = DoseUnit.tablet,
}) {
  return Medicine(
    id: id,
    name: 'Test $id',
    type: MedicineType.tablet,
    category: MedicineCategory.medication,
    quantity: quantity,
    unit: unit,
    schedule: schedule,
    startDate: startDate,
    endDate: endDate,
  );
}

void main() {
  group('Schedule.occurrencesOn', () {
    test('daily respects start and end bounds', () {
      final schedule = Schedule(kind: ScheduleKind.daily, times: [540, 1080]);
      final start = DateTime(2026, 12, 10);
      final end = DateTime(2026, 12, 12);

      expect(schedule.occurrencesOn(DateTime(2026, 12, 9), start, end), isEmpty);
      expect(
        schedule.occurrencesOn(DateTime(2026, 12, 10), start, end),
        [DateTime(2026, 12, 10, 9), DateTime(2026, 12, 10, 18)],
      );
      expect(schedule.occurrencesOn(DateTime(2026, 12, 13), start, end), isEmpty);
    });

    test('weekdays triggers only on selected days', () {
      final schedule = Schedule(
        kind: ScheduleKind.weekdays,
        times: [480],
        weekdays: {DateTime.monday, DateTime.friday},
      );
      final start = DateTime(2026, 12, 1);

      expect(schedule.occurrencesOn(DateTime(2026, 12, 7), start), hasLength(1));
      expect(schedule.occurrencesOn(DateTime(2026, 12, 8), start), isEmpty);
      expect(schedule.occurrencesOn(DateTime(2026, 12, 11), start), hasLength(1));
    });

    test('everyXDays uses interval from start date', () {
      final schedule = Schedule(
        kind: ScheduleKind.everyXDays,
        times: [600],
        interval: 3,
      );
      final start = DateTime(2026, 12, 1);

      expect(schedule.occurrencesOn(DateTime(2026, 12, 1), start), hasLength(1));
      expect(schedule.occurrencesOn(DateTime(2026, 12, 2), start), isEmpty);
      expect(schedule.occurrencesOn(DateTime(2026, 12, 4), start), hasLength(1));
    });

    test('everyXHours anchors from first time across days', () {
      final schedule = Schedule(
        kind: ScheduleKind.everyXHours,
        times: [8 * 60],
        interval: 8,
      );
      final start = DateTime(2026, 12, 1);

      expect(
        schedule.occurrencesOn(DateTime(2026, 12, 1), start),
        [DateTime(2026, 12, 1, 8), DateTime(2026, 12, 1, 16)],
      );
      expect(
        schedule.occurrencesOn(DateTime(2026, 12, 2), start),
        [
          DateTime(2026, 12, 2, 0),
          DateTime(2026, 12, 2, 8),
          DateTime(2026, 12, 2, 16),
        ],
      );
    });

    test('once triggers only on start date', () {
      final schedule = Schedule(kind: ScheduleKind.once, times: [720]);
      final start = DateTime(2026, 12, 5);

      expect(schedule.occurrencesOn(DateTime(2026, 12, 5), start), hasLength(1));
      expect(schedule.occurrencesOn(DateTime(2026, 12, 6), start), isEmpty);
    });
  });

  group('dosesFor', () {
    test('sorts chronologically and attaches matching logs', () {
      final day = DateTime(2026, 12, 22);
      final morning = _med(
        id: 'a',
        schedule: Schedule(kind: ScheduleKind.daily, times: [8 * 60]),
        startDate: day,
      );
      final evening = _med(
        id: 'b',
        schedule: Schedule(kind: ScheduleKind.daily, times: [20 * 60]),
        startDate: day,
      );
      final log = DoseLog(
        medicineId: 'a',
        scheduledAt: DateTime(2026, 12, 22, 8),
        status: DoseStatus.taken,
        loggedAt: DateTime(2026, 12, 22, 8, 5),
      );

      final result = dosesFor(day, [evening, morning], [log]);
      expect(result.map((d) => d.medicine.id), ['a', 'b']);
      expect(result.first.taken, isTrue);
      expect(result.last.log, isNull);
    });
  });

  group('ProfileValidators', () {
    test('validates name', () {
      expect(ProfileValidators.name(''), isNotNull);
      expect(ProfileValidators.name('A'), isNotNull);
      expect(ProfileValidators.name('Ali Khan'), isNull);
    });

    test('validates email', () {
      expect(ProfileValidators.email(''), isNotNull);
      expect(ProfileValidators.email('not-an-email'), isNotNull);
      expect(ProfileValidators.email('ali@example.com'), isNull);
    });

    test('allows empty phone and validates non-empty phone', () {
      expect(ProfileValidators.phone(''), isNull);
      expect(ProfileValidators.phone('123'), isNotNull);
      expect(ProfileValidators.phone('0300 1234567'), isNull);
      expect(ProfileValidators.phone('+92 300-1234567'), isNull);
    });
  });

  group('MedicineLabels', () {
    test('pluralizes units properly', () {
      final one = _med(
        id: '1',
        quantity: 1,
        unit: DoseUnit.tablet,
        schedule: Schedule(kind: ScheduleKind.daily, times: [540]),
        startDate: DateTime(2026, 12, 1),
      );
      final two = _med(
        id: '2',
        quantity: 2,
        unit: DoseUnit.tablet,
        schedule: Schedule(kind: ScheduleKind.daily, times: [540]),
        startDate: DateTime(2026, 12, 1),
      );
      final ml = _med(
        id: '3',
        quantity: 5,
        unit: DoseUnit.ml,
        schedule: Schedule(kind: ScheduleKind.daily, times: [540]),
        startDate: DateTime(2026, 12, 1),
      );

      expect(one.dose, '1 tablet');
      expect(two.dose, '2 tablets');
      expect(ml.dose, '5 ml');
    });

    test('formats 12-hour and 24-hour times', () {
      final evening = DateTime(2026, 12, 22, 18, 5);
      expect(timeLabel(evening, use24Hour: false), '06:05 PM');
      expect(timeLabel(evening, use24Hour: true), '18:05');

      final med = _med(
        id: 'fmt',
        schedule: Schedule(kind: ScheduleKind.daily, times: [18 * 60 + 5]),
        startDate: DateTime(2026, 12, 1),
      );
      final morning = DateTime(2026, 12, 22, 9);
      expect(med.nextDoseLabel(morning, use24Hour: false), 'Next: 6:05 PM');
      expect(med.nextDoseLabel(morning, use24Hour: true), 'Next: 18:05');
    });
  });

  group('AppSettings', () {
    test('round-trips through JSON map', () {
      const settings = AppSettings(
        remindersEnabled: false,
        soundEnabled: false,
        vibrationEnabled: true,
        timeFormat: '24-hour',
        firstDayOfWeek: 'Sunday',
      );
      final decoded = AppSettings.fromJson(settings.toJson());
      expect(decoded.remindersEnabled, isFalse);
      expect(decoded.soundEnabled, isFalse);
      expect(decoded.vibrationEnabled, isTrue);
      expect(decoded.use24Hour, isTrue);
      expect(decoded.startWeekOnSunday, isTrue);
    });
  });
}
