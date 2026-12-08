import 'package:flutter/material.dart';

class Medicine {
  const Medicine({
    required this.id,
    required this.name,
    required this.icon,
    required this.type,
    required this.category,
    required this.quantity,
    required this.unit,
    required this.frequency,
    required this.frequencyHint,
    required this.timeLabel,
    required this.instruction,
    required this.startDate,
    this.endDate,
    this.notes = '',
  });

  final String id;
  final String name;
  final IconData icon;
  final String type; // Capsule, Syrup …
  final String category; // Supplement …
  final String quantity; // "1", "5"
  final String unit; // "Capsule", "ml"
  final String frequency; // "Daily", "Every 8 hours"
  final String frequencyHint; // "Every day"
  final String timeLabel; // "09:00 AM" / "Next: 04:00 PM"
  final String instruction; // "After breakfast"
  final DateTime startDate;
  final DateTime? endDate;
  final String notes;

  /// "1 capsule"
  String get dose => '$quantity ${unit == 'ml' ? unit : unit.toLowerCase()}';
}

class DoseLog {
  const DoseLog({
    required this.medicine,
    required this.icon,
    required this.timeLabel,
    required this.dose,
    required this.taken,
  });

  final String medicine;
  final IconData icon;
  final String timeLabel;
  final String dose;
  final bool taken;
}
