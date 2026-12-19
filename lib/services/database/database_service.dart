import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../models/appointment/appointment_model.dart';
import '../../models/medicine/medicine_model.dart';
import '../../models/vitals/prescription_model.dart';
import '../../models/vitals/vital_model.dart';
import '../../models/auth/user_model.dart';
import '../../models/wellness/notification_log_model.dart';
import '../../models/wellness/water_intake_model.dart';

/// Singleton SQLite database service powering all offline-first data in Medicare Plus.
class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('medicare.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    if (!kIsWeb && (Platform.isWindows || Platform.isLinux)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 3,
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        role TEXT NOT NULL,
        phone TEXT,
        specialization TEXT,
        hospital TEXT,
        rating REAL,
        experience TEXT,
        bloodGroup TEXT,
        age TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE medicines (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER NOT NULL,
        name TEXT NOT NULL,
        dosage TEXT NOT NULL,
        type TEXT NOT NULL,
        time TEXT NOT NULL,
        frequency TEXT,
        mealRelation TEXT,
        startDate TEXT,
        endDate TEXT,
        isTaken INTEGER NOT NULL DEFAULT 0,
        notes TEXT,
        stockCount INTEGER NOT NULL DEFAULT 14,
        reminderEnabled INTEGER NOT NULL DEFAULT 1
      )
    ''');

    await db.execute('''
      CREATE TABLE appointments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        patientId INTEGER NOT NULL,
        patientName TEXT NOT NULL,
        doctorId INTEGER NOT NULL,
        doctorName TEXT NOT NULL,
        doctorSpecialization TEXT NOT NULL,
        date TEXT NOT NULL,
        time TEXT NOT NULL,
        problem TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'Pending',
        notes TEXT,
        consultationType TEXT NOT NULL DEFAULT 'Video Call'
      )
    ''');

    await db.execute('''
      CREATE TABLE vitals (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER NOT NULL,
        type TEXT NOT NULL,
        value TEXT NOT NULL,
        unit TEXT NOT NULL,
        status TEXT NOT NULL,
        recordedAt TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE water_intake (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER NOT NULL,
        amountMl INTEGER NOT NULL,
        date TEXT NOT NULL,
        time TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE notification_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER NOT NULL,
        title TEXT NOT NULL,
        body TEXT NOT NULL,
        type TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        isRead INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE prescriptions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        userId INTEGER NOT NULL,
        doctorName TEXT NOT NULL,
        hospitalName TEXT NOT NULL,
        diagnosis TEXT NOT NULL,
        medicinesList TEXT NOT NULL,
        date TEXT NOT NULL,
        notes TEXT,
        category TEXT NOT NULL DEFAULT 'Prescription'
      )
    ''');

    await _seedData(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _safeAddColumn(db, 'users', 'bloodGroup', "TEXT DEFAULT 'O+'");
      await _safeAddColumn(db, 'users', 'age', "TEXT DEFAULT '24'");
      await _safeAddColumn(db, 'medicines', 'stockCount', 'INTEGER NOT NULL DEFAULT 14');
      await _safeAddColumn(db, 'medicines', 'reminderEnabled', 'INTEGER NOT NULL DEFAULT 1');
      await _safeAddColumn(db, 'appointments', 'consultationType', "TEXT NOT NULL DEFAULT 'Video Call'");

      await db.execute('''
        CREATE TABLE IF NOT EXISTS water_intake (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          userId INTEGER NOT NULL,
          amountMl INTEGER NOT NULL,
          date TEXT NOT NULL,
          time TEXT NOT NULL
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS notification_logs (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          userId INTEGER NOT NULL,
          title TEXT NOT NULL,
          body TEXT NOT NULL,
          type TEXT NOT NULL,
          createdAt TEXT NOT NULL,
          isRead INTEGER NOT NULL DEFAULT 0
        )
      ''');
    }

    if (oldVersion < 3) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS prescriptions (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          userId INTEGER NOT NULL,
          doctorName TEXT NOT NULL,
          hospitalName TEXT NOT NULL,
          diagnosis TEXT NOT NULL,
          medicinesList TEXT NOT NULL,
          date TEXT NOT NULL,
          notes TEXT,
          category TEXT NOT NULL DEFAULT 'Prescription'
        )
      ''');
      await _seedPrescriptions(db);
    }
  }

  Future<void> _safeAddColumn(Database db, String table, String column, String definition) async {
    try {
      await db.execute('ALTER TABLE $table ADD COLUMN $column $definition');
    } catch (_) {}
  }

  Future<void> _seedData(Database db) async {
    await db.insert('users', {
      'id': 1,
      'name': 'Ali Ahmed',
      'email': 'patient@medicare.com',
      'password': '123',
      'role': 'patient',
      'phone': '+92 300 1234567',
      'specialization': '',
      'hospital': '',
      'rating': 5.0,
      'experience': '',
      'bloodGroup': 'B+',
      'age': '23',
    });

    await db.insert('users', {
      'id': 2,
      'name': 'Dr. Ayesha Malik',
      'email': 'doctor@medicare.com',
      'password': '123',
      'role': 'doctor',
      'phone': '+92 321 9876543',
      'specialization': 'General Physician & Cardiologist',
      'hospital': 'City Health Hospital, Lahore',
      'rating': 4.9,
      'experience': '8+ Years',
      'bloodGroup': 'O+',
      'age': '34',
    });

    await db.insert('users', {
      'id': 3,
      'name': 'Dr. Farhan Saeed',
      'email': 'farhan@medicare.com',
      'password': '123',
      'role': 'doctor',
      'phone': '+92 333 4455667',
      'specialization': 'Consultant Neurologist',
      'hospital': 'National Hospital & Medical Center',
      'rating': 4.8,
      'experience': '12+ Years',
      'bloodGroup': 'A+',
      'age': '41',
    });

    await db.insert('users', {
      'id': 4,
      'name': 'Dr. Fatima Noor',
      'email': 'fatima@medicare.com',
      'password': '123',
      'role': 'doctor',
      'phone': '+92 311 2233445',
      'specialization': 'Pediatrician (Child Specialist)',
      'hospital': 'Children Care Hospital',
      'rating': 4.9,
      'experience': '7+ Years',
      'bloodGroup': 'AB+',
      'age': '32',
    });

    await db.insert('users', {
      'id': 5,
      'name': 'Dr. Hamza Tariq',
      'email': 'hamza@medicare.com',
      'password': '123',
      'role': 'doctor',
      'phone': '+92 302 7788990',
      'specialization': 'Orthopedic Surgeon',
      'hospital': 'Shifa International Hospital',
      'rating': 4.7,
      'experience': '10+ Years',
      'bloodGroup': 'O-',
      'age': '38',
    });

    await db.insert('medicines', {
      'userId': 1,
      'name': 'Panadol Extra',
      'dosage': '500 mg (1 Tab)',
      'type': 'Tablet',
      'time': '08:00 AM',
      'frequency': 'Daily',
      'mealRelation': 'After Food',
      'startDate': '2026-12-18',
      'endDate': '2026-12-25',
      'isTaken': 1,
      'notes': 'For mild morning fever & headache',
      'stockCount': 12,
      'reminderEnabled': 1,
    });

    await db.insert('medicines', {
      'userId': 1,
      'name': 'Augmentin',
      'dosage': '625 mg (1 Tab)',
      'type': 'Tablet',
      'time': '02:00 PM',
      'frequency': 'Twice daily',
      'mealRelation': 'After Food',
      'startDate': '2026-12-18',
      'endDate': '2026-12-23',
      'isTaken': 0,
      'notes': 'Take with a full glass of water',
      'stockCount': 4,
      'reminderEnabled': 1,
    });

    await db.insert('medicines', {
      'userId': 1,
      'name': 'Hydryllin Syrup',
      'dosage': '10 ml (2 spoons)',
      'type': 'Syrup',
      'time': '09:30 PM',
      'frequency': 'Daily',
      'mealRelation': 'Before Sleep',
      'startDate': '2026-12-18',
      'endDate': '2026-12-23',
      'isTaken': 0,
      'notes': 'For dry cough relief',
      'stockCount': 10,
      'reminderEnabled': 1,
    });

    await db.insert('medicines', {
      'userId': 1,
      'name': 'Omega 3 Fish Oil',
      'dosage': '1000 mg (1 Softgel)',
      'type': 'Capsule',
      'time': '01:00 PM',
      'frequency': 'Daily',
      'mealRelation': 'With Food',
      'startDate': '2026-12-01',
      'endDate': '2026-12-30',
      'isTaken': 1,
      'notes': 'Daily heart & health supplement',
      'stockCount': 22,
      'reminderEnabled': 1,
    });

    await db.insert('appointments', {
      'patientId': 1,
      'patientName': 'Ali Ahmed',
      'doctorId': 2,
      'doctorName': 'Dr. Ayesha Malik',
      'doctorSpecialization': 'General Physician & Cardiologist',
      'date': '2026-12-22',
      'time': '11:00 AM',
      'problem': 'Routine blood pressure checkup and seasonal flu consultation.',
      'status': 'Approved',
      'notes': 'Please bring your previous prescription and BP chart.',
      'consultationType': 'Video Call',
    });

    await db.insert('appointments', {
      'patientId': 1,
      'patientName': 'Ali Ahmed',
      'doctorId': 5,
      'doctorName': 'Dr. Hamza Tariq',
      'doctorSpecialization': 'Orthopedic Surgeon',
      'date': '2026-12-10',
      'time': '04:30 PM',
      'problem': 'Right knee pain during running.',
      'status': 'Completed',
      'notes': 'Prescribed calcium supplements and knee support exercise.',
      'consultationType': 'In-Clinic',
    });

    await db.insert('vitals', {
      'userId': 1,
      'type': 'Blood Pressure',
      'value': '120/80',
      'unit': 'mmHg',
      'status': 'Normal',
      'recordedAt': 'Today, 08:30 AM',
    });

    await db.insert('vitals', {
      'userId': 1,
      'type': 'Blood Sugar',
      'value': '95',
      'unit': 'mg/dL',
      'status': 'Normal',
      'recordedAt': 'Yesterday, Fasting',
    });

    await db.insert('vitals', {
      'userId': 1,
      'type': 'Heart Rate',
      'value': '72',
      'unit': 'bpm',
      'status': 'Normal',
      'recordedAt': 'Today, 08:30 AM',
    });

    await db.insert('vitals', {
      'userId': 1,
      'type': 'Body Weight',
      'value': '68.5',
      'unit': 'kg',
      'status': 'Ideal',
      'recordedAt': 'This Week',
    });

    final today = _todayDateString();
    await db.insert('water_intake', {
      'userId': 1,
      'amountMl': 250,
      'date': today,
      'time': '08:15 AM',
    });
    await db.insert('water_intake', {
      'userId': 1,
      'amountMl': 250,
      'date': today,
      'time': '10:30 AM',
    });

    await db.insert('notification_logs', {
      'userId': 1,
      'title': 'Medicine Reminder Active',
      'body': 'Augmentin 625 mg scheduled for 02:00 PM (After Food).',
      'type': 'Medicine',
      'createdAt': 'Today, 08:00 AM',
      'isRead': 0,
    });
    await db.insert('notification_logs', {
      'userId': 1,
      'title': 'Appointment Approved',
      'body': 'Dr. Ayesha Malik confirmed your Video Call visit for 2026-12-22.',
      'type': 'Appointment',
      'createdAt': 'Yesterday',
      'isRead': 1,
    });

    await _seedPrescriptions(db);
  }

  Future<void> _seedPrescriptions(Database db) async {
    final existing = await db.query('prescriptions');
    if (existing.isNotEmpty) return;

    await db.insert('prescriptions', {
      'userId': 1,
      'doctorName': 'Dr. Ayesha Malik',
      'hospitalName': 'City Health Hospital, Lahore',
      'diagnosis': 'Seasonal Upper Respiratory Flu & Mild Fever',
      'medicinesList': 'Panadol Extra 500mg (1+0+1), Augmentin 625mg (1+0+1), Hydryllin Syrup (10ml HS)',
      'date': '2026-12-16',
      'notes': 'Drink warm fluids, take complete 5-day antibiotic course, rest well.',
      'category': 'Prescription',
    });

    await db.insert('prescriptions', {
      'userId': 1,
      'doctorName': 'Dr. Hamza Tariq',
      'hospitalName': 'Shifa International Hospital',
      'diagnosis': 'Complete Blood Count (CBC) & Vitamin D3 Panel',
      'medicinesList': 'Hb: 14.2 g/dL (Normal), WBC: 6,800/uL (Normal), Vitamin D3: 32 ng/mL',
      'date': '2026-12-10',
      'notes': 'All blood parameters within healthy reference range. Continue Omega-3 daily.',
      'category': 'Lab Report',
    });
  }

  static String _todayDateString() {
    final now = DateTime.now();
    return '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
  }

  // ================= USERS CRUD =================
  Future<UserModel?> login(String email, String password, String role) async {
    final db = await database;
    final maps = await db.query(
      'users',
      where: 'LOWER(email) = ? AND password = ? AND role = ?',
      whereArgs: [email.trim().toLowerCase(), password.trim(), role],
    );
    if (maps.isNotEmpty) return UserModel.fromMap(maps.first);
    return null;
  }

  Future<int> register(UserModel user) async {
    final db = await database;
    return await db.insert('users', user.toMap());
  }

  Future<int> updateUser(UserModel user) async {
    final db = await database;
    return await db.update('users', user.toMap(), where: 'id = ?', whereArgs: [user.id]);
  }

  Future<bool> isEmailRegistered(String email) async {
    final db = await database;
    final res = await db.query(
      'users',
      where: 'LOWER(email) = ?',
      whereArgs: [email.trim().toLowerCase()],
    );
    return res.isNotEmpty;
  }

  Future<List<UserModel>> getDoctors() async {
    final db = await database;
    final maps = await db.query('users', where: 'role = ?', whereArgs: ['doctor']);
    return maps.map((m) => UserModel.fromMap(m)).toList();
  }

  // ================= MEDICINES CRUD =================
  Future<List<MedicineModel>> getMedicines(int userId) async {
    final db = await database;
    final maps = await db.query('medicines', where: 'userId = ?', whereArgs: [userId], orderBy: 'id DESC');
    return maps.map((m) => MedicineModel.fromMap(m)).toList();
  }

  Future<int> insertMedicine(MedicineModel medicine) async {
    final db = await database;
    return await db.insert('medicines', medicine.toMap());
  }

  Future<int> updateMedicine(MedicineModel medicine) async {
    final db = await database;
    return await db.update('medicines', medicine.toMap(), where: 'id = ?', whereArgs: [medicine.id]);
  }

  Future<int> toggleMedicineTaken(int id, bool isTaken, int newStockCount) async {
    final db = await database;
    return await db.update(
      'medicines',
      {'isTaken': isTaken ? 1 : 0, 'stockCount': newStockCount},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> refillMedicineStock(int id, int newStockCount) async {
    final db = await database;
    return await db.update('medicines', {'stockCount': newStockCount}, where: 'id = ?', whereArgs: [id]);
  }

  Future<int> deleteMedicine(int id) async {
    final db = await database;
    return await db.delete('medicines', where: 'id = ?', whereArgs: [id]);
  }

  // ================= APPOINTMENTS CRUD =================
  Future<List<AppointmentModel>> getPatientAppointments(int patientId) async {
    final db = await database;
    final maps = await db.query('appointments', where: 'patientId = ?', whereArgs: [patientId], orderBy: 'id DESC');
    return maps.map((m) => AppointmentModel.fromMap(m)).toList();
  }

  Future<List<AppointmentModel>> getDoctorAppointments(int doctorId) async {
    final db = await database;
    final maps = await db.query('appointments', where: 'doctorId = ?', whereArgs: [doctorId], orderBy: 'id DESC');
    return maps.map((m) => AppointmentModel.fromMap(m)).toList();
  }

  Future<int> insertAppointment(AppointmentModel appointment) async {
    final db = await database;
    return await db.insert('appointments', appointment.toMap());
  }

  Future<int> updateAppointmentStatus(int id, String status, {String? notes}) async {
    final db = await database;
    final updateData = <String, dynamic>{'status': status};
    if (notes != null && notes.isNotEmpty) {
      updateData['notes'] = notes;
    }
    return await db.update('appointments', updateData, where: 'id = ?', whereArgs: [id]);
  }

  // ================= VITALS CRUD =================
  Future<List<VitalModel>> getVitals(int userId) async {
    final db = await database;
    final maps = await db.query('vitals', where: 'userId = ?', whereArgs: [userId], orderBy: 'id DESC');
    return maps.map((m) => VitalModel.fromMap(m)).toList();
  }

  Future<int> insertVital(VitalModel vital) async {
    final db = await database;
    return await db.insert('vitals', vital.toMap());
  }

  Future<int> deleteVital(int id) async {
    final db = await database;
    return await db.delete('vitals', where: 'id = ?', whereArgs: [id]);
  }

  // ================= PRESCRIPTIONS & REPORTS CRUD =================
  Future<List<PrescriptionModel>> getPrescriptions(int userId) async {
    final db = await database;
    final maps = await db.query('prescriptions', where: 'userId = ?', whereArgs: [userId], orderBy: 'id DESC');
    return maps.map((m) => PrescriptionModel.fromMap(m)).toList();
  }

  Future<int> insertPrescription(PrescriptionModel item) async {
    final db = await database;
    return await db.insert('prescriptions', item.toMap());
  }

  Future<int> deletePrescription(int id) async {
    final db = await database;
    return await db.delete('prescriptions', where: 'id = ?', whereArgs: [id]);
  }

  // ================= WATER INTAKE CRUD =================
  Future<List<WaterIntakeModel>> getTodayWaterIntakes(int userId, String date) async {
    final db = await database;
    final maps = await db.query(
      'water_intake',
      where: 'userId = ? AND date = ?',
      whereArgs: [userId, date],
      orderBy: 'id DESC',
    );
    return maps.map((m) => WaterIntakeModel.fromMap(m)).toList();
  }

  Future<int> insertWaterIntake(WaterIntakeModel intake) async {
    final db = await database;
    return await db.insert('water_intake', intake.toMap());
  }

  Future<int> deleteWaterIntake(int id) async {
    final db = await database;
    return await db.delete('water_intake', where: 'id = ?', whereArgs: [id]);
  }

  // ================= NOTIFICATION LOGS CRUD =================
  Future<List<NotificationLogModel>> getNotificationLogs(int userId) async {
    final db = await database;
    final maps = await db.query('notification_logs', where: 'userId = ?', whereArgs: [userId], orderBy: 'id DESC');
    return maps.map((m) => NotificationLogModel.fromMap(m)).toList();
  }

  Future<int> insertNotificationLog(NotificationLogModel log) async {
    final db = await database;
    return await db.insert('notification_logs', log.toMap());
  }

  Future<void> markAllNotificationsRead(int userId) async {
    final db = await database;
    await db.update('notification_logs', {'isRead': 1}, where: 'userId = ?', whereArgs: [userId]);
  }

  Future<void> clearNotificationLogs(int userId) async {
    final db = await database;
    await db.delete('notification_logs', where: 'userId = ?', whereArgs: [userId]);
  }
}
