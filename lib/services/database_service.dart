import 'dart:convert';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/medicine.dart';
import '../models/sample_data.dart';

/// All SQLite access for the app lives here.
class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  Future<Database>? _db;
  Future<Database> get _database => _db ??= _open();

  Future<Database> _open() async {
    return openDatabase(
      join(await getDatabasesPath(), 'medtime.db'),
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _create,
    );
  }

  Future<void> _create(Database db, int version) async {
    await db.execute('''
      CREATE TABLE medicines (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        category TEXT NOT NULL,
        quantity REAL NOT NULL,
        unit TEXT NOT NULL,
        schedule TEXT NOT NULL,
        startDate TEXT NOT NULL,
        endDate TEXT,
        instruction TEXT NOT NULL,
        notes TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE dose_logs (
        medicineId TEXT NOT NULL
          REFERENCES medicines(id) ON DELETE CASCADE,
        scheduledAt TEXT NOT NULL,
        status TEXT NOT NULL,
        loggedAt TEXT NOT NULL,
        PRIMARY KEY (medicineId, scheduledAt)
      )
    ''');

    // Demo medicines, added only when the database is first created.
    for (final m in sampleMedicines) {
      await db.insert('medicines', _toRow(m));
    }
  }

  Map<String, Object?> _toRow(Medicine m) => {
        ...m.toJson(),
        'schedule': jsonEncode(m.schedule.toJson()),
      };

  Medicine _fromRow(Map<String, Object?> row) => Medicine.fromJson({
        ...row,
        'schedule': jsonDecode(row['schedule'] as String),
      });

  Future<List<Medicine>> getMedicines() async {
    final db = await _database;
    final rows = await db.query('medicines', orderBy: 'name');
    return rows.map(_fromRow).toList();
  }

  /// Adds a new medicine or updates an existing one.
  Future<void> saveMedicine(Medicine m) async {
    final db = await _database;
    // Not "replace": that would delete the old row and its dose history.
    final updated = await db.update(
      'medicines',
      _toRow(m),
      where: 'id = ?',
      whereArgs: [m.id],
    );
    if (updated == 0) await db.insert('medicines', _toRow(m));
  }

  /// Also deletes this medicine's dose logs.
  Future<void> deleteMedicine(String id) async {
    final db = await _database;
    await db.delete('medicines', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<DoseLog>> getDoseLogs() async {
    final db = await _database;
    final rows = await db.query('dose_logs', orderBy: 'scheduledAt');
    return rows.map(DoseLog.fromJson).toList();
  }

  /// Logging the same dose again overwrites the earlier entry.
  Future<void> saveDoseLog(DoseLog log) async {
    final db = await _database;
    await db.insert(
      'dose_logs',
      log.toJson(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}