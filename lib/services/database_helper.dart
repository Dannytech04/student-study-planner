import 'package:path/path.dart';
import 'dart:async';
import 'package:sqflite/sqflite.dart';
import '../models/study_task.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('study_planner.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final String dbPath = await getDatabasesPath();
    final String path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        subject TEXT NOT NULL,
        type TEXT NOT NULL,
        priority TEXT NOT NULL,
        dueDate TEXT NOT NULL,
        targetMinutes INTEGER NOT NULL,
        notes TEXT NOT NULL,
        isCompleted INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE study_logs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        subject TEXT NOT NULL,
        minutes INTEGER NOT NULL,
        loggedAt TEXT NOT NULL
      )
    ''');
  }

  // Task CRUD Operations
  Future<StudyTask> insertTask(StudyTask task) async {
    final db = await database;
    final int id = await db.insert('tasks', task.toMap());
    return task.copyWith(id: id);
  }

  Future<List<StudyTask>> getAllTasks() async {
    final db = await database;
    final List<Map<String, Object?>> maps = await db.query('tasks');
    return maps.map((map) => StudyTask.fromMap(map)).toList();
  }

  Future<int> updateTask(StudyTask task) async {
    final db = await database;
    return await db.update(
      'tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<int> deleteTask(int id) async {
    final db = await database;
    return await db.delete(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Study Session Minutes Operations
  Future<void> insertStudyLog(String subject, int minutes) async {
    final db = await database;
    await db.insert('study_logs', {
      'subject': subject,
      'minutes': minutes,
      'loggedAt': DateTime.now().toIso8601String(),
    });
  }

  Future<Map<String, int>> getSubjectMinutesTotals() async {
    final db = await database;
    final List<Map<String, Object?>> rows = await db.rawQuery('''
      SELECT subject, SUM(minutes) as totalMinutes
      FROM study_logs
      GROUP BY subject
    ''');

    final Map<String, int> totals = {};
    for (final row in rows) {
      final String subject = row['subject'] as String;
      final int mins = (row['totalMinutes'] as num?)?.toInt() ?? 0;
      totals[subject] = mins;
    }
    return totals;
  }
}