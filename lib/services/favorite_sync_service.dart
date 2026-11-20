import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../database/database_helper.dart';
import '../models/game.dart';

class FavoriteSyncService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final DatabaseHelper _database = DatabaseHelper.instance;

  CollectionReference<Map<String, dynamic>> _favoritesCollection(
    String userUid,
  ) {
    return _firestore.collection('users').doc(userUid).collection('favorites');
  }

  // Envia um favorito para o Firestore.
  Future<void> enviarFavorito(Game game, String userUid) async {
    await _favoritesCollection(userUid).doc(game.id.toString()).set({
      'gameId': game.id,
      'name': game.name,
      'description': game.description,
      'backgroundImage': game.backgroundImage,
      'rating': game.rating,
      'released': game.released,
      'platforms': game.platforms,
      'genres': game.genres,
      'updatedAt': game.updatedAt,
      'isFavorite': true,
      'savedAt': FieldValue.serverTimestamp(),
    });
  }

  // Marca um favorito como removido.
  Future<void> removerFavorito(int gameId, String userUid) async {
    await _favoritesCollection(userUid).doc(gameId.toString()).set({
      'gameId': gameId,
      'isFavorite': false,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  // Recupera os favoritos ativos do Firestore.
  Future<List<Game>> baixarFavoritos(String userUid) async {
    final snapshot = await _favoritesCollection(
      userUid,
    ).where('isFavorite', isEqualTo: true).get();

    final jogos = <Game>[];

    for (final document in snapshot.docs) {
      final data = document.data();

      final game = Game(
        id: (data['gameId'] as num).toInt(),
        name: data['name'] ?? '',
        description: data['description'] ?? '',
        backgroundImage: data['backgroundImage'] ?? '',
        rating: (data['rating'] as num?)?.toDouble() ?? 0,
        released: data['released'] ?? '',
        platforms: List<String>.from(data['platforms'] ?? []),
        genres: List<String>.from(data['genres'] ?? []),
        updatedAt: data['updatedAt'] is Timestamp
            ? (data['updatedAt'] as Timestamp).toDate().toIso8601String()
            : data['updatedAt']?.toString() ?? '',
      );

      jogos.add(game);
    }

    return jogos;
  }

  // Atualiza o SQLite com os favoritos recuperados.
  Future<void> sincronizarFavoritos(String userUid) async {
    final favoritos = await baixarFavoritos(userUid);

    for (final game in favoritos) {
      await _database.saveGame(game);
      await _database.addFavorite(game.id, userUid: userUid);
    }
  }

  // Processa as operações pendentes da fila offline.
  Future<void> processarFila(String userUid) async {
    final tarefas = await _database.getPendingSync(userUid);

    for (final tarefa in tarefas) {
      try {
        final id = (tarefa['id'] as num).toInt();
        final action = tarefa['action'] as String;
        final payload =
            jsonDecode(tarefa['payload'] as String) as Map<String, dynamic>;

        if (action == 'add') {
          final rawId = payload['gameId'] ?? payload['id'];

          if (rawId is! num) {
            throw const FormatException('ID do jogo inválido.');
          }

          final gameId = rawId.toInt();

          // Busca a versão completa do jogo no SQLite.
          final game = await _database.getGameById(gameId);

          if (game == null) {
            throw StateError('Jogo não encontrado no SQLite.');
          }

          await enviarFavorito(game, userUid);
        } else if (action == 'remove') {
          final rawId = payload['gameId'];

          if (rawId is! num) {
            throw const FormatException('ID do jogo inválido.');
          }

          await removerFavorito(rawId.toInt(), userUid);
        } else {
          throw FormatException('Ação desconhecida: $action');
        }

        // Só remove a tarefa depois da confirmação da operação.
        await _database.removeSyncTask(id);
      } catch (e) {
        // Mantém a tarefa na fila para uma nova tentativa.
        continue;
      }
    }
  }
}
