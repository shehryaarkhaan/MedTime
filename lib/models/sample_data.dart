import 'medicine.dart';

/// Demo data until real storage is added.
final sampleMedicines = <Medicine>[
  Medicine(
    id: 'vitamin-d',
    name: 'Vitamin D',
    type: MedicineType.capsule,
    category: MedicineCategory.supplement,
    quantity: 1,
    unit: DoseUnit.capsule,
    schedule: Schedule(kind: ScheduleKind.daily, times: [9 * 60]),
    instruction: 'After breakfast',
    startDate: DateTime(2026, 12, 1),
    notes: 'Take with food',
  ),
  Medicine(
    id: 'omega-3',
    name: 'Omega 3',
    type: MedicineType.softgel,
    category: MedicineCategory.supplement,
    quantity: 1,
    unit: DoseUnit.softgel,
    schedule: Schedule(kind: ScheduleKind.daily, times: [13 * 60]),
    instruction: 'With food',
    startDate: DateTime(2026, 12, 1),
    notes: 'Take with food',
  ),
  Medicine(
    id: 'cough-syrup',
    name: 'Cough Syrup',
    type: MedicineType.syrup,
    category: MedicineCategory.medication,
    quantity: 5,
    unit: DoseUnit.ml,
    schedule: Schedule(
      kind: ScheduleKind.everyXHours,
      times: [8 * 60],
      interval: 8,
    ),
    instruction: 'After meals',
    startDate: DateTime(2026, 12, 1),
  ),
  Medicine(
    id: 'calcium',
    name: 'Calcium',
    type: MedicineType.tablet,
    category: MedicineCategory.supplement,
    quantity: 1,
    unit: DoseUnit.tablet,
    schedule: Schedule(
      kind: ScheduleKind.weekdays,
      times: [20 * 60],
      weekdays: {DateTime.monday, DateTime.wednesday, DateTime.friday},
    ),
    instruction: 'Before bed',
    startDate: DateTime(2026, 12, 1),
  ),
];

/// Null when no medicine has this id. Never substitute a different one.
Medicine? medicineById(String? id) =>
    sampleMedicines.where((m) => m.id == id).firstOrNull;

final sampleDoseLogs = <DoseLog>[
  DoseLog(
    medicineId: 'vitamin-d',
    scheduledAt: _today(9),
    status: DoseStatus.taken,
    loggedAt: _today(9),
  ),
];

DateTime _today(int hour) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day, hour);
}