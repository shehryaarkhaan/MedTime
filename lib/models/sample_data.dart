import '../theme/app_icons.dart';
import 'medicine.dart';

/// Demo data (the HTML prototype had no real storage).
/// Replace with a repository / database (Isar, Drift, sqflite, …).
final sampleMedicines = <Medicine>[
  Medicine(
    id: 'vitamin-d',
    name: 'Vitamin D',
    icon: AppIcons.pill,
    type: 'Capsule',
    category: 'Supplement',
    quantity: '1',
    unit: 'Capsule',
    frequency: 'Daily',
    frequencyHint: 'Every day',
    timeLabel: '09:00 AM',
    instruction: 'After breakfast',
    startDate: DateTime(2026, 12, 1),
    notes: 'Take with food',
  ),
  Medicine(
    id: 'omega-3',
    name: 'Omega 3',
    icon: AppIcons.sun,
    type: 'Softgel',
    category: 'Supplement',
    quantity: '1',
    unit: 'Softgel',
    frequency: 'Daily',
    frequencyHint: 'Every day',
    timeLabel: '01:00 PM',
    instruction: 'With food',
    startDate: DateTime(2026, 12, 1),
    notes: 'Take with food',
  ),
  Medicine(
    id: 'cough-syrup',
    name: 'Cough Syrup',
    icon: AppIcons.droplet,
    type: 'Syrup',
    category: 'Medication',
    quantity: '5',
    unit: 'ml',
    frequency: 'Every 8 hours',
    frequencyHint: 'Three times a day',
    timeLabel: 'Next: 04:00 PM',
    instruction: 'After meals',
    startDate: DateTime(2026, 12, 1),
  ),
  Medicine(
    id: 'calcium',
    name: 'Calcium',
    icon: AppIcons.pill,
    type: 'Tablet',
    category: 'Supplement',
    quantity: '1',
    unit: 'Tablet',
    frequency: 'Selected days',
    frequencyHint: 'Mon, Wed, Fri',
    timeLabel: '08:00 PM',
    instruction: 'Before bed',
    startDate: DateTime(2026, 12, 1),
  ),
];

Medicine medicineById(String? id) =>
    sampleMedicines.firstWhere((m) => m.id == id, orElse: () => sampleMedicines.first);

const sampleDoseLogs = <DoseLog>[
  DoseLog(medicine: 'Vitamin C', icon: AppIcons.pill, timeLabel: '08:00 AM', dose: '1 tablet', taken: true),
  DoseLog(medicine: 'Vitamin D', icon: AppIcons.pill, timeLabel: '09:00 AM', dose: '1 capsule', taken: true),
  DoseLog(medicine: 'Omega 3', icon: AppIcons.sun, timeLabel: '01:00 PM', dose: '1 softgel', taken: false),
];
