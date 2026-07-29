import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;

class DatabaseService {
  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _init();
    return _db!;
  }

  Future<Database> _init() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'frutilupii.db');
    return await openDatabase(
      path,
      version: 3,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            email TEXT UNIQUE,
            password TEXT,
            nombre TEXT,
            photo_url TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE reviews (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            movie_id INTEGER,
            user_id INTEGER,
            rating REAL,
            comment TEXT,
            created_at TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE favorites (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            movie_id INTEGER,
            user_id INTEGER,
            movie_data TEXT,
            created_at TEXT,
            UNIQUE(movie_id, user_id)
          )
        ''');
        await db.execute('''
          CREATE TABLE ratings (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            movie_id INTEGER,
            user_id INTEGER,
            rating REAL,
            created_at TEXT,
            UNIQUE(movie_id, user_id)
          )
        ''');
        await db.execute('''
          CREATE TABLE bookmarks (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            movie_id INTEGER,
            user_id INTEGER,
            movie_data TEXT,
            created_at TEXT,
            UNIQUE(movie_id, user_id)
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE favorites ADD COLUMN movie_data TEXT');
          await db.execute('''
            CREATE TABLE bookmarks (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              movie_id INTEGER,
              user_id INTEGER,
              movie_data TEXT,
              created_at TEXT,
              UNIQUE(movie_id, user_id)
            )
          ''');
        }
        if (oldVersion < 3) {
          await db.execute('ALTER TABLE users ADD COLUMN photo_url TEXT');
        }
      },
    );
  }

  Future<Map<String, dynamic>?> getUserByEmail(String email) async {
    final db = await database;
    final results = await db.query('users', where: 'email = ?', whereArgs: [email]);
    if (results.isEmpty) return null;
    return results.first;
  }

  Future<Map<String, dynamic>?> getUserByName(String name) async {
    final db = await database;
    final results = await db.query('users', where: 'nombre = ?', whereArgs: [name]);
    if (results.isEmpty) return null;
    return results.first;
  }

  Future<int> insertUser(Map<String, dynamic> user) async {
    final db = await database;
    return await db.insert('users', user);
  }

  Future<Map<String, dynamic>?> getUserById(int id) async {
    final db = await database;
    final results = await db.query('users', where: 'id = ?', whereArgs: [id]);
    if (results.isEmpty) return null;
    return results.first;
  }

  Future<void> updatePassword(int userId, String newPassword) async {
    final db = await database;
    await db.update('users', {'password': newPassword}, where: 'id = ?', whereArgs: [userId]);
  }

  Future<void> updatePhoto(int userId, String photoUrl) async {
    final db = await database;
    await db.update('users', {'photo_url': photoUrl}, where: 'id = ?', whereArgs: [userId]);
  }

  Future<void> insertReview(Map<String, dynamic> review) async {
    final db = await database;
    await db.insert('reviews', review);
  }

  Future<List<Map<String, dynamic>>> getReviews(int movieId) async {
    final db = await database;
    return await db.query('reviews', where: 'movie_id = ?', whereArgs: [movieId]);
  }

  Future<void> toggleFavorite(int movieId, int userId, {Map? movieData}) async {
    final db = await database;
    final existing = await db.query('favorites', where: 'movie_id = ? AND user_id = ?', whereArgs: [movieId, userId]);
    if (existing.isEmpty) {
      await db.insert('favorites', {
        'movie_id': movieId,
        'user_id': userId,
        'movie_data': movieData != null ? jsonEncode(movieData) : null,
        'created_at': DateTime.now().toIso8601String(),
      });
    } else {
      await db.delete('favorites', where: 'movie_id = ? AND user_id = ?', whereArgs: [movieId, userId]);
    }
  }

  Future<bool> isFavorite(int movieId, int userId) async {
    final db = await database;
    final results = await db.query('favorites', where: 'movie_id = ? AND user_id = ?', whereArgs: [movieId, userId]);
    return results.isNotEmpty;
  }

  Future<List<Map<String, dynamic>>> getFavorites(int userId) async {
    final db = await database;
    final results = await db.query('favorites',
      where: 'user_id = ?', whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
    return results.map((r) {
      final data = r['movie_data'] != null ? jsonDecode(r['movie_data'] as String) as Map<String, dynamic> : <String, dynamic>{};
      data['favorite_id'] = r['id'];
      data['created_at'] = r['created_at'];
      return data;
    }).toList();
  }

  Future<List<int>> getFavoriteMovieIds(int userId) async {
    final db = await database;
    final results = await db.query('favorites', where: 'user_id = ?', whereArgs: [userId]);
    return results.map((r) => r['movie_id'] as int).toList();
  }

  // ── Bookmarks ──────────────────────────────────────────────────
  Future<void> toggleBookmark(int movieId, int userId, {Map? movieData}) async {
    final db = await database;
    final existing = await db.query('bookmarks', where: 'movie_id = ? AND user_id = ?', whereArgs: [movieId, userId]);
    if (existing.isEmpty) {
      await db.insert('bookmarks', {
        'movie_id': movieId,
        'user_id': userId,
        'movie_data': movieData != null ? jsonEncode(movieData) : null,
        'created_at': DateTime.now().toIso8601String(),
      });
    } else {
      await db.delete('bookmarks', where: 'movie_id = ? AND user_id = ?', whereArgs: [movieId, userId]);
    }
  }

  Future<bool> isBookmarked(int movieId, int userId) async {
    final db = await database;
    final results = await db.query('bookmarks', where: 'movie_id = ? AND user_id = ?', whereArgs: [movieId, userId]);
    return results.isNotEmpty;
  }

  Future<List<Map<String, dynamic>>> getBookmarks(int userId) async {
    final db = await database;
    final results = await db.query('bookmarks',
      where: 'user_id = ?', whereArgs: [userId],
      orderBy: 'created_at DESC',
    );
    return results.map((r) {
      final data = r['movie_data'] != null ? jsonDecode(r['movie_data'] as String) as Map<String, dynamic> : <String, dynamic>{};
      data['bookmark_id'] = r['id'];
      data['created_at'] = r['created_at'];
      return data;
    }).toList();
  }

  Future<void> setRating(int movieId, int userId, double rating) async {
    final db = await database;
    await db.insert(
      'ratings',
      {'movie_id': movieId, 'user_id': userId, 'rating': rating, 'created_at': DateTime.now().toIso8601String()},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<double?> getRating(int movieId, int userId) async {
    final db = await database;
    final results = await db.query('ratings', where: 'movie_id = ? AND user_id = ?', whereArgs: [movieId, userId]);
    if (results.isEmpty) return null;
    return results.first['rating'] as double;
  }

  Future<int> getCount(String table, int userId) async {
    final db = await database;
    final result = await db.rawQuery('SELECT COUNT(*) as c FROM $table WHERE user_id = ?', [userId]);
    return result.first['c'] as int? ?? 0;
  }
}
