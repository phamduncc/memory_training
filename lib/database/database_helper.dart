import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('memory_training.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        level INTEGER DEFAULT 1,
        xp INTEGER DEFAULT 0,
        best_score INTEGER DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE games (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER,
        type TEXT NOT NULL,
        score INTEGER DEFAULT 0,
        date TEXT NOT NULL,
        duration INTEGER DEFAULT 0,
        correct INTEGER DEFAULT 0,
        total INTEGER DEFAULT 0,
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE leaderboard (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL,
        score INTEGER DEFAULT 0,
        rank TEXT DEFAULT 'Beginner'
      )
    ''');

    await db.insert('users', {
      'name': 'Player',
      'level': 1,
      'xp': 0,
      'best_score': 0,
    });
  }

  // User operations
  Future<Map<String, dynamic>> getUser() async {
    final db = await database;
    final results = await db.query('users', limit: 1);
    if (results.isEmpty) {
      await db.insert('users', {
        'name': 'Player',
        'level': 1,
        'xp': 0,
        'best_score': 0,
      });
      return (await db.query('users', limit: 1)).first;
    }
    return results.first;
  }

  Future<void> updateUser(Map<String, dynamic> user) async {
    final db = await database;
    await db.update('users', user, where: 'id = ?', whereArgs: [user['id']]);
  }

  // Game operations
  Future<int> insertGame(Map<String, dynamic> game) async {
    final db = await database;
    return await db.insert('games', game);
  }

  Future<List<Map<String, dynamic>>> getGames({int? userId}) async {
    final db = await database;
    if (userId != null) {
      return await db.query('games',
          where: 'user_id = ?', whereArgs: [userId], orderBy: 'date DESC');
    }
    return await db.query('games', orderBy: 'date DESC');
  }

  Future<List<Map<String, dynamic>>> getRecentGames(int userId,
      {int limit = 10}) async {
    final db = await database;
    return await db.query('games',
        where: 'user_id = ?',
        whereArgs: [userId],
        orderBy: 'date DESC',
        limit: limit);
  }

  Future<Map<String, dynamic>> getStatistics(int userId) async {
    final db = await database;

    final gamesCount = Sqflite.firstIntValue(await db.rawQuery(
            'SELECT COUNT(*) FROM games WHERE user_id = ?', [userId])) ??
        0;

    final bestScore = Sqflite.firstIntValue(await db.rawQuery(
            'SELECT MAX(score) FROM games WHERE user_id = ?', [userId])) ??
        0;

    final totalCorrect = Sqflite.firstIntValue(await db.rawQuery(
            'SELECT SUM(correct) FROM games WHERE user_id = ?', [userId])) ??
        0;

    final totalQuestions = Sqflite.firstIntValue(await db.rawQuery(
            'SELECT SUM(total) FROM games WHERE user_id = ?', [userId])) ??
        0;

    final accuracy = totalQuestions > 0
        ? (totalCorrect / totalQuestions * 100).round()
        : 0;

    // Per-game stats
    final memoryCardsGames = Sqflite.firstIntValue(await db.rawQuery(
            "SELECT COUNT(*) FROM games WHERE user_id = ? AND type = 'memory_cards'",
            [userId])) ??
        0;
    final numberMemoryGames = Sqflite.firstIntValue(await db.rawQuery(
            "SELECT COUNT(*) FROM games WHERE user_id = ? AND type = 'number_memory'",
            [userId])) ??
        0;
    final colorMemoryGames = Sqflite.firstIntValue(await db.rawQuery(
            "SELECT COUNT(*) FROM games WHERE user_id = ? AND type = 'color_memory'",
            [userId])) ??
        0;
    final patternMemoryGames = Sqflite.firstIntValue(await db.rawQuery(
            "SELECT COUNT(*) FROM games WHERE user_id = ? AND type = 'pattern_memory'",
            [userId])) ??
        0;

    return {
      'gamesPlayed': gamesCount,
      'bestScore': bestScore,
      'accuracy': accuracy,
      'totalCorrect': totalCorrect,
      'totalQuestions': totalQuestions,
      'memoryCardsGames': memoryCardsGames,
      'numberMemoryGames': numberMemoryGames,
      'colorMemoryGames': colorMemoryGames,
      'patternMemoryGames': patternMemoryGames,
    };
  }

  // Leaderboard
  Future<void> updateLeaderboard(
      String username, int score, String rank) async {
    final db = await database;
    final existing = await db.query('leaderboard',
        where: 'username = ?', whereArgs: [username]);
    if (existing.isEmpty) {
      await db.insert(
          'leaderboard', {'username': username, 'score': score, 'rank': rank});
    } else {
      if (score > (existing.first['score'] as int)) {
        await db.update('leaderboard', {'score': score, 'rank': rank},
            where: 'username = ?', whereArgs: [username]);
      }
    }
  }

  Future<List<Map<String, dynamic>>> getLeaderboard() async {
    final db = await database;
    return await db.query('leaderboard', orderBy: 'score DESC', limit: 50);
  }

  // Daily challenge
  Future<bool> hasDailyChallengeToday(int userId) async {
    final db = await database;
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final result = await db.rawQuery(
        "SELECT COUNT(*) FROM games WHERE user_id = ? AND type = 'daily_challenge' AND date LIKE ?",
        [userId, '$today%']);
    return (Sqflite.firstIntValue(result) ?? 0) > 0;
  }
}
