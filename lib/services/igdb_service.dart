import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/game.dart';
import '../models/trailer.dart';

//atualizado para buscar também o trailer pelo id
class IgdbService {
  static const String baseUrl = 'https://igdb-backend.gamedexleo.workers.dev';

  Future<List<Game>> searchGames(String search) async {
    if (search.trim().length < 2) {
      return [];
    }

    final uri = Uri.parse(
      '$baseUrl/games',
    ).replace(queryParameters: {'q': search.trim(), 'limit': '20'});

    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Erro ao buscar jogos: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final gamesJson = data['games'] as List<dynamic>;

    return gamesJson
        .map((item) => Game.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<List<Game>> getPopularGames({int limit = 20}) async {
    final uri = Uri.parse(
      '$baseUrl/games/popular',
    ).replace(queryParameters: {'limit': limit.toString()});

    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception(
        'Erro ao carregar jogos populares: ${response.statusCode}',
      );
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final gamesJson = data['games'] as List<dynamic>;

    return gamesJson
        .map((item) => Game.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Game> getGameById(int id) async {
    final uri = Uri.parse('$baseUrl/games/$id');

    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Erro ao carregar jogo: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    return Game.fromJson(data);
  }

  // Busca os trailers do jogo.

  Future<List<Trailer>> getGameTrailers(int gameId) async {
    final uri = Uri.parse('$baseUrl/games/$gameId');

    final response = await http.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Erro ao buscar trailers: ${response.statusCode}');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;

    final videos = data['videos'] as List<dynamic>? ?? [];

    return videos
        .whereType<Map<String, dynamic>>()
        .map((video) => Trailer.fromIgdbJson(video, gameId: gameId))
        .where((trailer) => trailer.videoUrl.isNotEmpty)
        .toList();
  }
}
