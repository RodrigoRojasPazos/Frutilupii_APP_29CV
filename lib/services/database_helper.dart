import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

class DatabaseHelper {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  static Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'frutilupii.db');
    return openDatabase(
      path,
      version: 2,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE usuarios (
            id         INTEGER PRIMARY KEY AUTOINCREMENT,
            nombre     TEXT    NOT NULL,
            apellido   TEXT    NOT NULL,
            correo     TEXT    NOT NULL UNIQUE,
            password   TEXT    NOT NULL DEFAULT '',
            google_id  TEXT,
            created_at TEXT    NOT NULL
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        for (var v = oldVersion; v < newVersion; v++) {
          if (v == 1) {
            await db.execute('ALTER TABLE usuarios ADD COLUMN google_id TEXT');
          }
        }
      },
    );
  }

  static Future<int> insertUsuario(Map<String, dynamic> usuario) async {
    final db = await database;
    return db.insert('usuarios', usuario, conflictAlgorithm: ConflictAlgorithm.abort);
  }

  static Future<bool> correoExiste(String correo) async {
    final db = await database;
    final result = await db.query('usuarios', where: 'correo = ?', whereArgs: [correo], limit: 1);
    return result.isNotEmpty;
  }

  static Future<Map<String, dynamic>?> login(String correo, String password) async {
    final db = await database;
    final result = await db.query(
      'usuarios',
      where: 'correo = ? AND password = ?',
      whereArgs: [correo, password],
      limit: 1,
    );
    return result.isNotEmpty ? result.first : null;
  }

  static Future<Map<String, dynamic>?> loginWithGoogle(String correo, String googleId) async {
    final db = await database;
    final result = await db.query(
      'usuarios',
      where: 'correo = ? OR google_id = ?',
      whereArgs: [correo, googleId],
      limit: 1,
    );
    if (result.isNotEmpty) {
      final user = result.first;
      if (user['google_id'] == null) {
        await db.update('usuarios', {'google_id': googleId}, where: 'id = ?', whereArgs: [user['id']]);
      }
      return user;
    }
    return null;
  }
}
