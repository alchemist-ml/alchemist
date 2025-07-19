import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBHelper {
  static final DBHelper instance = DBHelper.init();
  static Database? db;

  DBHelper.init();

  Future<Database> get database async {
    if (db != null) return db!;
    db = await createDB();
    return db!;
  }

  Future<Database> createDB() async {
    final path = join(await getDatabasesPath(), 'reactions.db');
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE history (
            r1 TEXT,
            r2 TEXT,
            time TEXT
          )
        ''');
      },
    );
  }

  Future<int> add(String r1, String r2) async {
    final db = await database;
    return await db.insert('history', {
      'r1': r1,
      'r2': r2,
      'time': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Map<String, dynamic>>> getAll() async {
    final db = await database;
    return await db.query('history', orderBy: 'time DESC');
  }

  Future<void> clear() async {
    final db = await database;
    await db.delete('history');
  }
}