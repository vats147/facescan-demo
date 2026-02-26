import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/employee.dart';
import '../models/punch_log.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'facial_scan.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE employees (
        id TEXT PRIMARY KEY,
        employeeId TEXT UNIQUE,
        fullName TEXT,
        role TEXT,
        department TEXT,
        imagePath TEXT,
        faceEmbedding TEXT,
        registeredAt TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE punch_logs (
        id TEXT PRIMARY KEY,
        employeeId TEXT,
        employeeName TEXT,
        role TEXT,
        punchCode TEXT,
        punchLabel TEXT,
        timestamp TEXT,
        notes TEXT
      )
    ''');
  }

  // Employee Methods
  Future<int> insertEmployee(Employee employee) async {
    Database db = await database;
    return await db.insert('employees', employee.toMap());
  }

  Future<List<Employee>> getAllEmployees() async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query('employees');
    return List.generate(maps.length, (i) {
      return Employee.fromMap(maps[i]);
    });
  }

  Future<int> deleteEmployee(String id) async {
    Database db = await database;
    return await db.delete('employees', where: 'id = ?', whereArgs: [id]);
  }

  // Punch Log Methods
  Future<int> insertPunchLog(PunchLog log) async {
    Database db = await database;
    return await db.insert('punch_logs', log.toMap());
  }

  Future<List<PunchLog>> getAllPunchLogs() async {
    Database db = await database;
    final List<Map<String, dynamic>> maps = await db.query('punch_logs', orderBy: 'timestamp DESC');
    return List.generate(maps.length, (i) {
      return PunchLog.fromMap(maps[i]);
    });
  }
}
