import 'package:flutter/foundation.dart';

import '../models/dose.dart';
import '../models/medicine.dart';
import 'database_service.dart';

/// Holds the saved data in memory and tells the screens when it changes.
class MedicineStore extends ChangeNotifier {
  MedicineStore._();
  static final MedicineStore instance = MedicineStore._();

  final _db = DatabaseService.instance;

  List<Medicine> _medicines = [];
  List<DoseLog> _logs = [];

  List<Medicine> get medicines => List.unmodifiable(_medicines);
  List<DoseLog> get logs => List.unmodifiable(_logs);

  /// Null when no medicine has this id.
  Medicine? byId(String? id) =>
      _medicines.where((m) => m.id == id).firstOrNull;

  List<Dose> dosesOn(DateTime day) => dosesFor(day, _medicines, _logs);

  Future<void> load() async {
    _medicines = await _db.getMedicines();
    _logs = await _db.getDoseLogs();
    notifyListeners();
  }

  Future<void> save(Medicine medicine) async {
    await _db.saveMedicine(medicine);
    await load();
  }

  Future<void> delete(String id) async {
    await _db.deleteMedicine(id);
    await load();
  }

  /// Marks today's earliest unlogged dose as taken.
  /// Returns null if there is nothing left to mark today.
  Future<Dose?> markNextDoseTaken(String medicineId) async {
    final now = DateTime.now();
    final dose = dosesOn(now)
        .where((d) => d.medicine.id == medicineId && d.log == null)
        .firstOrNull;
    if (dose == null) return null;

    await _db.saveDoseLog(
      DoseLog(
        medicineId: medicineId,
        scheduledAt: dose.at,
        status: DoseStatus.taken,
        loggedAt: now,
      ),
    );
    await load();
    return dose;
  }
}