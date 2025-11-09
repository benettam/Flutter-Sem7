import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'timer_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('timers.db');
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
    await db.execute('''
      CREATE TABLE timers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        duration INTEGER NOT NULL,
        isCompleted INTEGER NOT NULL
      )
    ''');
  }

  Future<int> insertTimer(TimerModel timer) async {
    final db = await instance.database;
    return await db.insert('timers', timer.toMap());
  }

  Future<List<TimerModel>> getAllTimers() async {
    final db = await instance.database;
    final result = await db.query('timers');
    return result.map((map) => TimerModel.fromMap(map)).toList();
  }

  Future<int> updateTimer(TimerModel timer) async {
    final db = await instance.database;
    return await db.update(
      'timers',
      timer.toMap(),
      where: 'id = ?',
      whereArgs: [timer.id],
    );
  }

  Future<void> deleteAll() async {
    final db = await instance.database;
    await db.delete('timers');
  }
}
