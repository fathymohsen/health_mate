import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart'
    show databaseFactoryFfi, sqfliteFfiInit;

import '../models/doctor.dart';
import '../models/dose_log.dart';
import '../models/health_reading.dart';
import '../models/medication.dart';

class DbHelper {
  DbHelper._();
  static final DbHelper instance = DbHelper._();

  static const _dbName = 'health_mate.db';
  static const _dbVersion = 1;

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final dbDir = await getDatabasesPath();
    final dbPath = p.join(dbDir, _dbName);

    return openDatabase(
      dbPath,
      version: _dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await _createTables(db);
        await _seedInitialData(db);
      },
    );
  }

  Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE medications (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        dosage TEXT NOT NULL,
        form TEXT NOT NULL,
        times TEXT NOT NULL,
        meal_timing TEXT NOT NULL,
        stock INTEGER NOT NULL DEFAULT 30,
        notes TEXT DEFAULT '',
        color_index INTEGER NOT NULL DEFAULT 0,
        is_active INTEGER NOT NULL DEFAULT 1,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE dose_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        medication_id INTEGER NOT NULL,
        date TEXT NOT NULL,
        scheduled_time TEXT NOT NULL,
        status TEXT NOT NULL,
        logged_at TEXT NOT NULL,
        UNIQUE(medication_id, date, scheduled_time),
        FOREIGN KEY (medication_id) REFERENCES medications(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE health_readings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL,
        value1 REAL NOT NULL,
        value2 REAL,
        context TEXT NOT NULL,
        note TEXT DEFAULT '',
        recorded_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE doctors (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        specialty TEXT NOT NULL,
        phone TEXT NOT NULL,
        clinic_address TEXT DEFAULT '',
        next_visit TEXT DEFAULT '',
        is_emergency INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  Future<void> _seedInitialData(Database db) async {
    final now = DateTime.now();
    final today = DateFormat('yyyy-MM-dd').format(now);

    final med1Id = await db.insert(
      'medications',
      Medication(
        name: 'Concor 5mg',
        dosage: '1 tablet',
        form: 'tablet',
        times: ['08:00'],
        mealTiming: 'after_meal',
        stock: 18,
        notes: 'For blood pressure control',
        colorIndex: 0,
      ).toMap(),
    );

    final med2Id = await db.insert(
      'medications',
      Medication(
        name: 'Glucophage 1000mg',
        dosage: '1 tablet',
        form: 'tablet',
        times: ['09:00', '21:00'],
        mealTiming: 'after_meal',
        stock: 24,
        notes: 'Take after breakfast and dinner',
        colorIndex: 1,
      ).toMap(),
    );

    await db.insert(
      'medications',
      Medication(
        name: 'Vitamin D3 5000 IU',
        dosage: '1 capsule',
        form: 'capsule',
        times: ['14:00'],
        mealTiming: 'after_meal',
        stock: 4,
        notes: 'Refill soon',
        colorIndex: 2,
      ).toMap(),
    );

    await db.insert(
      'medications',
      Medication(
        name: 'Panadol Extra',
        dosage: '2 tablets',
        form: 'tablet',
        times: ['22:00'],
        mealTiming: 'anytime',
        stock: 12,
        notes: 'When needed for headache',
        colorIndex: 3,
      ).toMap(),
    );

    // Mark morning dose as already taken so daily progress looks realistic
    await db.insert(
      'dose_logs',
      DoseLog(
        medicationId: med1Id,
        date: today,
        scheduledTime: '08:00',
        status: 'taken',
        loggedAt: now.subtract(const Duration(hours: 2)),
      ).toMap(),
    );

    await db.insert(
      'dose_logs',
      DoseLog(
        medicationId: med2Id,
        date: today,
        scheduledTime: '09:00',
        status: 'taken',
        loggedAt: now.subtract(const Duration(hours: 1)),
      ).toMap(),
    );

    // Sample blood pressure readings across the last few days
    final sampleReadings = [
      HealthReading(
        type: 'bp',
        value1: 128,
        value2: 82,
        context: 'morning',
        note: 'Normal morning check',
        recordedAt: now.subtract(const Duration(days: 4)),
      ),
      HealthReading(
        type: 'bp',
        value1: 135,
        value2: 86,
        context: 'evening',
        note: 'After work',
        recordedAt: now.subtract(const Duration(days: 3)),
      ),
      HealthReading(
        type: 'bp',
        value1: 124,
        value2: 79,
        context: 'resting',
        recordedAt: now.subtract(const Duration(days: 2)),
      ),
      HealthReading(
        type: 'bp',
        value1: 142,
        value2: 91,
        context: 'evening',
        note: 'Felt slight headache',
        recordedAt: now.subtract(const Duration(days: 1)),
      ),
      HealthReading(
        type: 'bp',
        value1: 122,
        value2: 80,
        context: 'morning',
        recordedAt: now.subtract(const Duration(hours: 3)),
      ),
      // Sample blood sugar readings
      HealthReading(
        type: 'sugar',
        value1: 108,
        context: 'fasting',
        recordedAt: now.subtract(const Duration(days: 4)),
      ),
      HealthReading(
        type: 'sugar',
        value1: 146,
        context: 'after_meal',
        note: '2 hours after lunch',
        recordedAt: now.subtract(const Duration(days: 3)),
      ),
      HealthReading(
        type: 'sugar',
        value1: 112,
        context: 'fasting',
        recordedAt: now.subtract(const Duration(days: 2)),
      ),
      HealthReading(
        type: 'sugar',
        value1: 162,
        context: 'after_meal',
        recordedAt: now.subtract(const Duration(days: 1)),
      ),
      HealthReading(
        type: 'sugar',
        value1: 104,
        context: 'fasting',
        recordedAt: now.subtract(const Duration(hours: 4)),
      ),
    ];

    for (final r in sampleReadings) {
      await db.insert('health_readings', r.toMap());
    }

    // Sample doctors & emergency contacts
    final sampleDoctors = [
      Doctor(
        name: 'د. أحمد السيد / Dr. Ahmed El-Sayed',
        specialty: 'Internal Medicine',
        phone: '01012345678',
        clinicAddress: 'Nasr City - Makram Ebeid St.',
        nextVisit: '24/12/2026 - 6:00 PM',
        isEmergency: false,
      ),
      Doctor(
        name: 'د. منى حسن / Dr. Mona Hassan',
        specialty: 'Cardiology',
        phone: '01198765432',
        clinicAddress: 'Dokki - Tahrir St.',
        nextVisit: '05/01/2027 - 4:30 PM',
        isEmergency: false,
      ),
      Doctor(
        name: 'الإسعاف المصري / Ambulance',
        specialty: 'Emergency',
        phone: '123',
        clinicAddress: '24/7 Emergency Hotline',
        isEmergency: true,
      ),
      Doctor(
        name: 'صيدلية العزبي / El-Ezaby Pharmacy',
        specialty: 'Pharmacy Hotline',
        phone: '19600',
        clinicAddress: 'Delivery 24/7',
        isEmergency: true,
      ),
    ];

    for (final d in sampleDoctors) {
      await db.insert('doctors', d.toMap());
    }
  }

  // --- Medications CRUD ---

  Future<List<Medication>> getMedications() async {
    final db = await database;
    final rows = await db.query('medications', orderBy: 'is_active DESC, id DESC');
    return rows.map(Medication.fromMap).toList();
  }

  Future<int> insertMedication(Medication med) async {
    final db = await database;
    return db.insert('medications', med.toMap());
  }

  Future<int> updateMedication(Medication med) async {
    final db = await database;
    return db.update(
      'medications',
      med.toMap(),
      where: 'id = ?',
      whereArgs: [med.id],
    );
  }

  Future<int> deleteMedication(int id) async {
    final db = await database;
    return db.delete('medications', where: 'id = ?', whereArgs: [id]);
  }

  // --- Dose Logs ---

  Future<List<DoseLog>> getLogsForDate(String date) async {
    final db = await database;
    final rows = await db.query(
      'dose_logs',
      where: 'date = ?',
      whereArgs: [date],
    );
    return rows.map(DoseLog.fromMap).toList();
  }

  Future<List<DoseLog>> getLogsForMedication(int medicationId) async {
    final db = await database;
    final rows = await db.query(
      'dose_logs',
      where: 'medication_id = ?',
      whereArgs: [medicationId],
      orderBy: 'date DESC, scheduled_time DESC',
      limit: 30,
    );
    return rows.map(DoseLog.fromMap).toList();
  }

  Future<void> upsertDoseLog(DoseLog log) async {
    final db = await database;
    await db.insert(
      'dose_logs',
      log.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteDoseLog({
    required int medicationId,
    required String date,
    required String scheduledTime,
  }) async {
    final db = await database;
    await db.delete(
      'dose_logs',
      where: 'medication_id = ? AND date = ? AND scheduled_time = ?',
      whereArgs: [medicationId, date, scheduledTime],
    );
  }

  // --- Health Readings ---

  Future<List<HealthReading>> getReadings({String? type}) async {
    final db = await database;
    final rows = await db.query(
      'health_readings',
      where: type != null ? 'type = ?' : null,
      whereArgs: type != null ? [type] : null,
      orderBy: 'recorded_at DESC',
    );
    return rows.map(HealthReading.fromMap).toList();
  }

  Future<int> insertReading(HealthReading reading) async {
    final db = await database;
    return db.insert('health_readings', reading.toMap());
  }

  Future<int> deleteReading(int id) async {
    final db = await database;
    return db.delete('health_readings', where: 'id = ?', whereArgs: [id]);
  }

  // --- Doctors ---

  Future<List<Doctor>> getDoctors() async {
    final db = await database;
    final rows = await db.query(
      'doctors',
      orderBy: 'is_emergency DESC, id DESC',
    );
    return rows.map(Doctor.fromMap).toList();
  }

  Future<int> insertDoctor(Doctor doctor) async {
    final db = await database;
    return db.insert('doctors', doctor.toMap());
  }

  Future<int> updateDoctor(Doctor doctor) async {
    final db = await database;
    return db.update(
      'doctors',
      doctor.toMap(),
      where: 'id = ?',
      whereArgs: [doctor.id],
    );
  }

  Future<int> deleteDoctor(int id) async {
    final db = await database;
    return db.delete('doctors', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> resetDemoData() async {
    final db = await database;
    await db.delete('dose_logs');
    await db.delete('medications');
    await db.delete('health_readings');
    await db.delete('doctors');
    await _seedInitialData(db);
  }
}
