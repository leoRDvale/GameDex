import 'dart:convert';

class Game {
  final int id;
  final String name;
  final String description;
  final String backgroundImage;
  final double rating;
  final String released;
  final List<String> platforms;
  final List<String> genres;
  final String updatedAt;

  Game({
    required this.id,
    required this.name,
    this.description = '',
    this.backgroundImage = '',
    this.rating = 0,
    this.released = '',
    this.platforms = const [],
    this.genres = const [],
    required this.updatedAt,
  });

  // Converte os dados recebidos da IGDB para Game.
  factory Game.fromJson(Map<String, dynamic> json) {
    final cover = json['cover'] as Map<String, dynamic>?;

    final imageId = cover?['image_id'];

    final releaseTimestamp = json['first_release_date'];

    final releaseDate = releaseTimestamp is num
        ? DateTime.fromMillisecondsSinceEpoch(
            releaseTimestamp.toInt() * 1000,
          ).toIso8601String().split('T').first
        : '';

    final ratingValue = json['rating'];

    return Game(
      id: (json['id'] as num?)?.toInt() ?? 0,

      name: json['name']?.toString() ?? '',

      description: json['summary']?.toString() ?? '',

      backgroundImage: imageId != null
          ? 'https://images.igdb.com/igdb/image/upload/t_cover_big/$imageId.jpg'
          : '',

      rating: ratingValue is num ? ratingValue.toDouble() / 20 : 0,

      released: releaseDate,

      platforms: (json['platforms'] as List? ?? [])
          .whereType<Map>()
          .map((p) => p['name']?.toString() ?? '')
          .where((name) => name.isNotEmpty)
          .toList(),

      genres: (json['genres'] as List? ?? [])
          .whereType<Map>()
          .map((g) => g['name']?.toString() ?? '')
          .where((name) => name.isNotEmpty)
          .toList(),

      updatedAt: DateTime.now().toIso8601String(),
    );
  }

  // Converte Game para o formato/ estrutura do SQLite.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'background_image': backgroundImage,
      'rating': rating,
      'released': released,
      'platforms': jsonEncode(platforms),
      'genres': jsonEncode(genres),
      'updated_at': updatedAt,
    };
  }

  // Recupera um jogo armazenado no SQLite.
  factory Game.fromMap(Map<String, dynamic> map) {
    return Game(
      id: (map['id'] as num).toInt(),
      name: map['name'] ?? '',
      description: map['description'] ?? '',
      backgroundImage: map['background_image'] ?? '',
      rating: (map['rating'] as num?)?.toDouble() ?? 0,
      released: map['released'] ?? '',
      platforms: List<String>.from(jsonDecode(map['platforms'] ?? '[]')),
      genres: List<String>.from(jsonDecode(map['genres'] ?? '[]')),
      updatedAt: map['updated_at'] ?? '',
    );
  }
}
