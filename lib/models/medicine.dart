import 'schedule.dart';

export 'schedule.dart';

enum MedicineType { tablet, capsule, softgel, syrup, injection, drops }

enum DoseUnit { tablet, capsule, softgel, ml, drops }

enum MedicineCategory { medication, supplement }

class Medicine {
  const Medicine({
    required this.id,
    required this.name,
    required this.type,
    required this.category,
    required this.quantity,
    required this.unit,
    required this.schedule,
    required this.startDate,
    this.endDate,
    this.instruction = '',
    this.notes = '',
  });

  final String id;
  final String name;
  final MedicineType type;
  final MedicineCategory category;
  final double quantity;
  final DoseUnit unit;
  final Schedule schedule;
  final DateTime startDate;
  final DateTime? endDate;
  final String instruction;
  final String notes;

  /// Every time this medicine is due on [day].
  List<DateTime> dosesOn(DateTime day) =>
      schedule.occurrencesOn(day, startDate, endDate);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'type': type.name,
        'category': category.name,
        'quantity': quantity,
        'unit': unit.name,
        'schedule': schedule.toJson(),
        'startDate': startDate.toIso8601String(),
        'endDate': endDate?.toIso8601String(),
        'instruction': instruction,
        'notes': notes,
      };

  factory Medicine.fromJson(Map<String, dynamic> json) => Medicine(
        id: json['id'] as String,
        name: json['name'] as String,
        type: MedicineType.values.byName(json['type'] as String),
        category: MedicineCategory.values.byName(json['category'] as String),
        quantity: (json['quantity'] as num).toDouble(),
        unit: DoseUnit.values.byName(json['unit'] as String),
        schedule: Schedule.fromJson(json['schedule'] as Map<String, dynamic>),
        startDate: DateTime.parse(json['startDate'] as String),
        endDate: json['endDate'] == null
            ? null
            : DateTime.parse(json['endDate'] as String),
        instruction: json['instruction'] as String,
        notes: json['notes'] as String,
      );
}

/// A scheduled dose with no log is either upcoming or missed.
enum DoseStatus { taken, skipped }

class DoseLog {
  const DoseLog({
    required this.medicineId,
    required this.scheduledAt,
    required this.status,
    required this.loggedAt,
  });

  final String medicineId;
  final DateTime scheduledAt;
  final DoseStatus status;
  final DateTime loggedAt;

  Map<String, dynamic> toJson() => {
        'medicineId': medicineId,
        'scheduledAt': scheduledAt.toIso8601String(),
        'status': status.name,
        'loggedAt': loggedAt.toIso8601String(),
      };

  factory DoseLog.fromJson(Map<String, dynamic> json) => DoseLog(
        medicineId: json['medicineId'] as String,
        scheduledAt: DateTime.parse(json['scheduledAt'] as String),
        status: DoseStatus.values.byName(json['status'] as String),
        loggedAt: DateTime.parse(json['loggedAt'] as String),
      );
}