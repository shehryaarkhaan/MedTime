import 'dart:convert';

import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/app_settings.dart';
import '../models/medicine.dart';
import '../models/sample_data.dart';
import '../models/user_profile.dart';

/// All SQLite access for the app lives here.
class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  Future<Database>? _db;
  Future<Database> get _database => _db ??= _open();

  Future<Database> _open() async {
    return openDatabase(
      join(await getDatabasesPath(), 'medtime.db'),
      version: 3,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _create,
      onUpgrade: _upgrade,
      onOpen: _ensureExtraTables,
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
    await _ensureExtraTables(db);

    // Demo medicines, added only when the database is first created.
    for (final m in sampleMedicines) {
      await db.insert('medicines', _toRow(m));
    }
  }

  /// Keeps the data of phones that already have older versions.
  Future<void> _upgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) await _createProfileTable(db);
    if (oldVersion < 3) await _createSettingsTable(db);
  }

  Future<void> _ensureExtraTables(Database db) async {
    await _createProfileTable(db);
    await _createSettingsTable(db);
  }

  /// One row only: the profile of the person using this phone.
  Future<void> _createProfileTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS profile (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        name TEXT NOT NULL,
        email TEXT NOT NULL,
        phone TEXT NOT NULL
      )
    ''');
  }

  /// One row only: user preferences for this phone.
  Future<void> _createSettingsTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS settings (
        id INTEGER PRIMARY KEY CHECK (id = 1),
        remindersEnabled INTEGER NOT NULL,
        soundEnabled INTEGER NOT NULL,
        vibrationEnabled INTEGER NOT NULL,
        timeFormat TEXT NOT NULL,
        firstDayOfWeek TEXT NOT NULL
      )
    ''');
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

  /// An empty profile if none has been saved yet.
  Future<UserProfile> getProfile() async {
    final db = await _database;
    final rows = await db.query('profile', where: 'id = 1');
    return rows.isEmpty ? const UserProfile() : UserProfile.fromJson(rows.first);
  }

  Future<void> saveProfile(UserProfile profile) async {
    final db = await _database;
    await db.insert(
      'profile',
      {'id': 1, ...profile.toJson()},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Default settings if none have been saved yet.
  Future<AppSettings> getSettings() async {
    final db = await _database;
    final rows = await db.query('settings', where: 'id = 1');
    return rows.isEmpty ? const AppSettings() : AppSettings.fromJson(rows.first);
  }

  Future<void> saveSettings(AppSettings settings) async {
    final db = await _database;
    await db.insert(
      'settings',
      {'id': 1, ...settings.toJson()},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}