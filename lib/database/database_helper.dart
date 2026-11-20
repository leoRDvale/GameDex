import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/game.dart';
import '../models/trailer.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('gamedex.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Tabela de jogos
    await db.execute('''
      CREATE TABLE games (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT,
        background_image TEXT,
        rating REAL,
        released TEXT,
        platforms TEXT,
        genres TEXT,
        updated_at TEXT
      )
    ''');

    // Tabela de favoritos
    await db.execute('''
      CREATE TABLE favorites (
        user_uid TEXT NOT NULL,
        game_id INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        PRIMARY KEY (user_uid, game_id)
      )
    ''');

    // Tabela de link dos trailers
    await db.execute('''
      CREATE TABLE trailers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        game_id INTEGER NOT NULL,
        name TEXT,
        video_url TEXT,
        preview_image TEXT
      )
    ''');

    // Fila de sincronização com Firebase
    await db.execute('''
      CREATE TABLE sync_queue (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_uid TEXT NOT NULL,
        entity TEXT NOT NULL,
        action TEXT NOT NULL,
        payload TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  // jogos

  Future<void> saveGame(Game game) async {
    final db = await database;

    await db.insert(
      'games',
      game.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> saveGames(List<Game> games) async {
    final db = await database;

    final batch = db.batch();

    for (final game in games) {
      batch.insert(
        'games',
        game.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }

    await batch.commit(noResult: true);
  }

  Future<List<Game>> getGames() async {
    final db = await database;

    final result = await db.query('games', orderBy: 'name ASC');

    return result.map((e) => Game.fromMap(e)).toList();
  }

  Future<Game?> getGameById(int id) async {
    final db = await database;

    final result = await db.query(
      'games',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (result.isEmpty) return null;

    return Game.fromMap(result.first);
  }

  //favoritos

  Future<void> addFavorite(int gameId, {String userUid = 'local'}) async {
    final db = await database;

    await db.insert('favorites', {
      'user_uid': userUid,
      'game_id': gameId,
      'created_at': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<void> removeFavorite(int gameId, {String userUid = 'local'}) async {
    final db = await database;

    await db.delete(
      'favorites',
      where: 'game_id = ? AND user_uid = ?',
      whereArgs: [gameId, userUid],
    );
  }

  Future<bool> isFavorite(int gameId, {String userUid = 'local'}) async {
    final db = await database;

    final result = await db.query(
      'favorites',
      where: 'game_id = ? AND user_uid = ?',
      whereArgs: [gameId, userUid],
    );

    return result.isNotEmpty;
  }

  // Rverifica os favoritos do sql e sincroniza com o firebase

  Future<List<int>> getFavoriteIds({required String userUid}) async {
    final db = await database;

    final result = await db.query(
      'favorites',
      columns: ['game_id'],
      where: 'user_uid = ?',
      whereArgs: [userUid],
    );

    return result.map((item) => (item['game_id'] as num).toInt()).toList();
  }

  Future<List<Game>> getFavorites({String userUid = 'local'}) async {
    final db = await database;

    final result = await db.rawQuery(
      '''
      SELECT games.*
      FROM games
      INNER JOIN favorites
      ON games.id = favorites.game_id
      WHERE favorites.user_uid = ?
      ORDER BY favorites.created_at DESC
    ''',
      [userUid],
    );

    return result.map((e) => Game.fromMap(e)).toList();
  }

  // metodo de salvar os dados do trailer

  Future<void> saveTrailer(Trailer trailer) async {
    final db = await database;

    await db.insert(
      'trailers',
      trailer.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Trailer>> getTrailers(int gameId) async {
    final db = await database;

    final result = await db.query(
      'trailers',
      where: 'game_id = ?',
      whereArgs: [gameId],
    );

    return result.map((e) => Trailer.fromMap(e)).toList();
  }

  //metodo para sincronizar

  Future<void> addSyncTask({
    required String userUid,
    required String entity,
    required String action,
    required String payload,
  }) async {
    final db = await database;

    await db.insert('sync_queue', {
      'user_uid': userUid,
      'entity': entity,
      'action': action,
      'payload': payload,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Map<String, dynamic>>> getPendingSync(String userUid) async {
    final db = await database;

    return await db.query(
      'sync_queue',
      where: 'user_uid = ?',
      whereArgs: [userUid],
      orderBy: 'id ASC',
    );
  }

  Future<void> removeSyncTask(int id) async {
    final db = await database;

    await db.delete('sync_queue', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
    _database = null;
  }
}
