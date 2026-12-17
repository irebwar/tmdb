import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../error/exceptions.dart';

/// SQLite Database Helper for managing local offline persistence of the Watchlist.
class DatabaseHelper {
  static const String _databaseName = 'tmdb_watchlist.db';
  static const int _databaseVersion = 1;

  static const String tableWatchlist = 'watchlist';

  static const String columnId = 'id';
  static const String columnTitle = 'title';
  static const String columnOverview = 'overview';
  static const String columnPosterPath = 'poster_path';
  static const String columnBackdropPath = 'backdrop_path';
  static const String columnReleaseDate = 'release_date';
  static const String columnVoteAverage = 'vote_average';
  static const String columnVoteCount = 'vote_count';
  static const String columnAddedAt = 'added_at';

  static Database? _database;

  /// Returns the singleton database instance, initializing if needed.
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    try {
      final databasesPath = await getDatabasesPath();
      final path = p.join(databasesPath, _databaseName);

      return await openDatabase(
        path,
        version: _databaseVersion,
        onCreate: _onCreate,
      );
    } catch (e) {
      throw LocalDatabaseException(
        message: 'Failed to initialize local database: $e',
      );
    }
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $tableWatchlist (
        $columnId INTEGER PRIMARY KEY,
        $columnTitle TEXT NOT NULL,
        $columnOverview TEXT NOT NULL,
        $columnPosterPath TEXT,
        $columnBackdropPath TEXT,
        $columnReleaseDate TEXT NOT NULL,
        $columnVoteAverage REAL NOT NULL,
        $columnVoteCount INTEGER NOT NULL,
        $columnAddedAt INTEGER NOT NULL
      )
    ''');
  }

  /// Inserts a movie into the watchlist. Replaces if already exists.
  Future<int> insertWatchlistMovie(Map<String, dynamic> row) async {
    try {
      final db = await database;
      return await db.insert(
        tableWatchlist,
        row,
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    } catch (e) {
      throw LocalDatabaseException(
        message: 'Failed to insert movie into watchlist: $e',
      );
    }
  }

  /// Deletes a movie from the watchlist by ID.
  Future<int> deleteWatchlistMovie(int id) async {
    try {
      final db = await database;
      return await db.delete(
        tableWatchlist,
        where: '$columnId = ?',
        whereArgs: [id],
      );
    } catch (e) {
      throw LocalDatabaseException(
        message: 'Failed to remove movie from watchlist: $e',
      );
    }
  }

  /// Retrieves all movies in the watchlist ordered by added date (newest first).
  Future<List<Map<String, dynamic>>> getWatchlistMovies() async {
    try {
      final db = await database;
      return await db.query(tableWatchlist, orderBy: '$columnAddedAt DESC');
    } catch (e) {
      throw LocalDatabaseException(
        message: 'Failed to load watchlist from local storage: $e',
      );
    }
  }

  /// Checks if a movie with given ID is currently in the watchlist.
  Future<bool> isMovieInWatchlist(int id) async {
    try {
      final db = await database;
      final result = await db.query(
        tableWatchlist,
        columns: [columnId],
        where: '$columnId = ?',
        whereArgs: [id],
        limit: 1,
      );
      return result.isNotEmpty;
    } catch (e) {
      throw LocalDatabaseException(
        message: 'Failed to verify watchlist status: $e',
      );
    }
  }
}
