// ============================================================
// database_helper.dart
// SQLite Database Helper – Singleton pattern
// Handles all CRUD operations for the students table
// ============================================================

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'student_model.dart';

/// Singleton database helper that manages the local SQLite database.
class DatabaseHelper {
  // Singleton instance – only one DB connection throughout the app
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  // Private constructor for singleton
  DatabaseHelper._internal();

  // Database configuration constants
  static const String _dbName = 'workshop8.db';
  static const int _dbVersion = 1;
  static const String _tableName = 'students';

  /// Returns the database instance, initializing it if needed.
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  /// Opens/creates the SQLite database file and creates tables.
  Future<Database> _initDatabase() async {
    // Get the device's default database path
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return await openDatabase(
      path,
      version: _dbVersion,
      onCreate: _createTables, // Called only when DB is first created
    );
  }

  /// SQL DDL: Create the students table on first launch.
  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableName (
        id      INTEGER PRIMARY KEY AUTOINCREMENT,
        name    TEXT    NOT NULL,
        course  TEXT    NOT NULL,
        grade   TEXT    NOT NULL
      )
    ''');
  }

  // ============================================================
  // CRUD Operations
  // ============================================================

  /// CREATE – Insert a new student record.
  /// Returns the auto-generated row ID.
  Future<int> insertStudent(Student student) async {
    final db = await database;
    return await db.insert(
      _tableName,
      student.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// READ – Retrieve all student records ordered by name.
  Future<List<Student>> getAllStudents() async {
    final db = await database;
    final maps = await db.query(_tableName, orderBy: 'name ASC');
    return maps.map((m) => Student.fromMap(m)).toList();
  }

  /// READ – Retrieve a single student by ID.
  Future<Student?> getStudentById(int id) async {
    final db = await database;
    final maps = await db.query(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return Student.fromMap(maps.first);
  }

  /// UPDATE – Modify an existing student record.
  /// Returns the number of rows affected (should be 1).
  Future<int> updateStudent(Student student) async {
    final db = await database;
    return await db.update(
      _tableName,
      student.toMap(),
      where: 'id = ?',
      whereArgs: [student.id],
    );
  }

  /// DELETE – Remove a student record by ID.
  /// Returns the number of rows deleted (should be 1).
  Future<int> deleteStudent(int id) async {
    final db = await database;
    return await db.delete(
      _tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// BATCH INSERT – Insert multiple students at once (used for JSON import).
  /// Runs inside a transaction for atomicity.
  Future<void> insertMultipleStudents(List<Student> students) async {
    final db = await database;
    final batch = db.batch();
    for (final student in students) {
      batch.insert(
        _tableName,
        student.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  /// DELETE ALL – Clears the entire students table.
  Future<int> deleteAllStudents() async {
    final db = await database;
    return await db.delete(_tableName);
  }

  /// Close the database connection (call in app dispose if needed).
  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}