import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static Database? _db;

  static Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  static Future<Database> _initDB() async {
    final path = join(await getDatabasesPath(), 'notes.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE notes (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT
          )
        ''');
      },
    );
  }

  static Future<int> insert(String title) async {
    final database = await db;
    return database.insert('notes', {'title': title});
  }

  static Future<List<Map<String, dynamic>>> getAll() async {
    final database = await db;
    return database.query('notes');
  }

  static Future<int> update(int id, String title) async {
    final database = await db;
    return database.update(
      'notes',
      {'title': title},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  static Future<int> delete(int id) async {
    final database = await db;
    return database.delete(
      'notes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
