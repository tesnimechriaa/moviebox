import 'dart:convert';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/movie.dart';
import '../models/user.dart';

class DBHelper {
  static final DBHelper instance = DBHelper._init();
  static Database? _database;

  DBHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('moviebox.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE,
        email TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE watchlist (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        tmdb_id INTEGER NOT NULL,
        title TEXT NOT NULL,
        overview TEXT,
        poster_path TEXT,
        backdrop_path TEXT,
        vote_average REAL,
        release_date TEXT,
        is_watched INTEGER DEFAULT 0,
        personal_rating REAL DEFAULT 0.0,
        personal_note TEXT DEFAULT '',
        UNIQUE(user_id, tmdb_id),
        FOREIGN KEY (user_id) REFERENCES users(id)
      )
    ''');
  }

  // ==================== AUTHENTIFICATION ====================

  String _hashPassword(String password) {
    final bytes = utf8.encode(password);
    final encoded = base64Encode(bytes);
    final doubleHash = base64Encode(utf8.encode(encoded));
    return doubleHash;
  }

  Future<User?> registerUser(String username, String email, String password) async {
    final db = await instance.database;
    try {
      final id = await db.insert('users', {
        'username': username,
        'email': email,
        'password_hash': _hashPassword(password),
      });
      return User(id: id, username: username, email: email);
    } catch (e) {
      return null;
    }
  }

  Future<User?> loginUser(String email, String password) async {
    final db = await instance.database;
    final result = await db.query(
      'users',
      where: 'email = ? AND password_hash = ?',
      whereArgs: [email, _hashPassword(password)],
    );

    if (result.isNotEmpty) {
      return User.fromMap(result.first);
    }
    return null;
  }

  // ==================== CRUD WATCHLIST ====================

  Future<int> insertMovie(Movie movie, int userId) async {
    final db = await instance.database;
    final map = movie.toMap();
    map['user_id'] = userId;
    return await db.insert(
      'watchlist',
      map,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Movie>> getWatchlist(int userId, {String sortBy = 'id DESC'}) async {
    final db = await instance.database;
    final result = await db.query(
      'watchlist',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: sortBy,
    );
    return result.map((e) => Movie.fromMap(e)).toList();
  }

  Future<List<Movie>> getFilteredWatchlist(
      int userId, {
        bool? isWatched,
        String sortBy = 'id DESC',
      }) async {
    final db = await instance.database;

    String where = 'user_id = ?';
    List<dynamic> whereArgs = [userId];

    if (isWatched != null) {
      where += ' AND is_watched = ?';
      whereArgs.add(isWatched ? 1 : 0);
    }

    final result = await db.query(
      'watchlist',
      where: where,
      whereArgs: whereArgs,
      orderBy: sortBy,
    );
    return result.map((e) => Movie.fromMap(e)).toList();
  }

  Future<bool> isInWatchlist(int tmdbId, int userId) async {
    final db = await instance.database;
    final result = await db.query(
      'watchlist',
      where: 'tmdb_id = ? AND user_id = ?',
      whereArgs: [tmdbId, userId],
    );
    return result.isNotEmpty;
  }

  Future<int> updateMovie(Movie movie) async {
    final db = await instance.database;
    return await db.update(
      'watchlist',
      movie.toMap(),
      where: 'id = ?',
      whereArgs: [movie.localId],
    );
  }

  Future<int> deleteMovie(int id) async {
    final db = await instance.database;
    return await db.delete(
      'watchlist',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteMovieByTmdbId(int tmdbId, int userId) async {
    final db = await instance.database;
    return await db.delete(
      'watchlist',
      where: 'tmdb_id = ? AND user_id = ?',
      whereArgs: [tmdbId, userId],
    );
  }

  // ==================== STATISTIQUES ====================

  Future<int> getWatchlistCount(int userId) async {
    final db = await instance.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM watchlist WHERE user_id = ?',
      [userId],
    );
    return result.first['count'] as int;
  }

  Future<int> getWatchedCount(int userId) async {
    final db = await instance.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM watchlist WHERE user_id = ? AND is_watched = 1',
      [userId],
    );
    return result.first['count'] as int;
  }
}