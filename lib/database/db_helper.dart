import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/task.dart';
import '../models/subtask.dart';

class DBHelper {
  static Database? _database;
  static final DBHelper instance = DBHelper._init();

  DBHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('tasks.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    // Tasks table
    await db.execute('''
      CREATE TABLE tasks(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        dueDate TEXT NOT NULL,
        dueTime TEXT,
        isCompleted INTEGER DEFAULT 0,
        isRepeating INTEGER DEFAULT 0,
        repeatDays TEXT,
        category TEXT DEFAULT 'General',
        progress INTEGER DEFAULT 0
      )
    ''');

    // Subtasks table
    await db.execute('''
      CREATE TABLE subtasks(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        taskId INTEGER NOT NULL,
        title TEXT NOT NULL,
        isCompleted INTEGER DEFAULT 0,
        FOREIGN KEY (taskId) REFERENCES tasks(id) ON DELETE CASCADE
      )
    ''');
  }

  // ═══════════════════════════════
  // TASK FUNCTIONS
  // ═══════════════════════════════

  // Task add karna
  Future<int> insertTask(Task task) async {
    final db = await database;
    return await db.insert('tasks', task.toMap());
  }

  // Sab tasks lena
  Future<List<Task>> getAllTasks() async {
    final db = await database;
    final maps = await db.query('tasks', orderBy: 'dueDate ASC');
    return maps.map((map) => Task.fromMap(map)).toList();
  }

  // Aaj ke tasks
  Future<List<Task>> getTodayTasks() async {
    final db = await database;
    final today = DateTime.now();
    final todayStr =
        '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    final maps = await db.query(
      'tasks',
      where: 'dueDate = ? AND isCompleted = 0',
      whereArgs: [todayStr],
    );
    return maps.map((map) => Task.fromMap(map)).toList();
  }

  // Completed tasks
  Future<List<Task>> getCompletedTasks() async {
    final db = await database;
    final maps = await db.query(
      'tasks',
      where: 'isCompleted = 1',
      orderBy: 'dueDate DESC',
    );
    return maps.map((map) => Task.fromMap(map)).toList();
  }

  // Repeated tasks
  Future<List<Task>> getRepeatedTasks() async {
    final db = await database;
    final maps = await db.query(
      'tasks',
      where: 'isRepeating = 1',
      orderBy: 'dueDate ASC',
    );
    return maps.map((map) => Task.fromMap(map)).toList();
  }

  // Task update karna
  Future<int> updateTask(Task task) async {
    final db = await database;
    return await db.update(
      'tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  // Task complete mark karna
  Future<int> markTaskCompleted(int id, bool isCompleted) async {
    final db = await database;
    return await db.update(
      'tasks',
      {'isCompleted': isCompleted ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Task delete karna
  Future<int> deleteTask(int id) async {
    final db = await database;
    return await db.delete(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ═══════════════════════════════
  // SUBTASK FUNCTIONS
  // ═══════════════════════════════

  // Subtask add karna
  Future<int> insertSubtask(Subtask subtask) async {
    final db = await database;
    return await db.insert('subtasks', subtask.toMap());
  }

  // Kisi task ke sab subtasks lena
  Future<List<Subtask>> getSubtasks(int taskId) async {
    final db = await database;
    final maps = await db.query(
      'subtasks',
      where: 'taskId = ?',
      whereArgs: [taskId],
    );
    return maps.map((map) => Subtask.fromMap(map)).toList();
  }

  // Subtask complete mark karna
  Future<int> markSubtaskCompleted(int id, bool isCompleted) async {
    final db = await database;
    return await db.update(
      'subtasks',
      {'isCompleted': isCompleted ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Subtask delete karna
  Future<int> deleteSubtask(int id) async {
    final db = await database;
    return await db.delete(
      'subtasks',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // Database band karna
  Future close() async {
    final db = await database;
    db.close();
  }
}