import 'dart:convert';

import 'package:gamedex/database/database_helper.dart';
import 'package:gamedex/models/trailer.dart';

import '../models/game.dart';
import '../services/favorite_sync_service.dart';

class GameRepository {
  final DatabaseHelper _database = DatabaseHelper.instance;
  final FavoriteSyncService _favoriteSync = FavoriteSyncService();

  // Retorna os jogos armazenados localmente.
  Future<List<Game>> getLocalGames() async {
    return await _database.getGames();
  }

  // Busca um jogo específico no SQLite.
  Future<Game?> getGameById(int id) async {
    return await _database.getGameById(id);
  }

  // Salva um jogo no SQLite.
  Future<void> saveGame(Game game) async {
    await _database.saveGame(game);
  }

  // Salva vários jogos no SQLite.
  Future<void> saveGames(List<Game> games) async {
    await _database.saveGames(games);
  }

  // Retorna os favoritos locais do usuário.
  Future<List<Game>> getFavorites(String userUid) async {
    return await _database.getFavorites(userUid: userUid);
  }

  // Adiciona favorito localmente e tenta sincronizar com o Firestore.
  Future<void> addFavorite(int gameId, String userUid) async {
    // Primeiro salva no SQLite.
    await _database.addFavorite(gameId, userUid: userUid);

    final game = await _database.getGameById(gameId);

    if (game == null) {
      // Registra a operação para processamento posterior.
      await _database.addSyncTask(
        userUid: userUid,
        entity: 'favorite',
        action: 'add',
        payload: jsonEncode({'gameId': gameId}),
      );
      return;
    }

    try {
      await _favoriteSync.enviarFavorito(game, userUid);
    } catch (e) {
      // Se falhar, mantém a operação na fila local.
      await _database.addSyncTask(
        userUid: userUid,
        entity: 'favorite',
        action: 'add',
        payload: jsonEncode(game.toMap()),
      );
    }
  }

  // Remove favorito localmente e tenta sincronizar com o Firestore.
  Future<void> removeFavorite(int gameId, String userUid) async {
    // Primeiro remove do SQLite.
    await _database.removeFavorite(gameId, userUid: userUid);

    try {
      await _favoriteSync.removerFavorito(gameId, userUid);
    } catch (e) {
      // Se falhar, registra a remoção na fila.
      await _database.addSyncTask(
        userUid: userUid,
        entity: 'favorite',
        action: 'remove',
        payload: jsonEncode({'gameId': gameId}),
      );
    }
  }

  // Verifica se um jogo está nos favoritos.
  Future<bool> isFavorite(int gameId, String userUid) async {
    return await _database.isFavorite(gameId, userUid: userUid);
  }

  // Salva os dados do trailer.
  Future<void> saveTrailer(Trailer trailer) async {
    await _database.saveTrailer(trailer);
  }

  Future<List<Trailer>> getTrailers(int gameId) async {
    return await _database.getTrailers(gameId);
  }
}
