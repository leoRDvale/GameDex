class Trailer {
  final int? id;
  final int gameId;
  final String name;
  final String videoUrl;
  final String previewImage;

  Trailer({
    this.id,
    required this.gameId,
    required this.name,
    required this.videoUrl,
    this.previewImage = '',
  });

  // Converte os dados recebidos da IGDB.
  factory Trailer.fromIgdbJson(
    Map<String, dynamic> json, {
    required int gameId,
  }) {
    final videoId = json['video_id']?.toString() ?? '';

    return Trailer(
      gameId: gameId,
      name: json['name']?.toString() ?? 'Trailer',

      videoUrl: videoId.isNotEmpty
          ? 'https://www.youtube.com/watch?v=$videoId'
          : '',

      previewImage: videoId.isNotEmpty
          ? 'https://img.youtube.com/vi/$videoId/hqdefault.jpg'
          : '',
    );
  }

  // Converte Trailer para o formato do SQLite.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'game_id': gameId,
      'name': name,
      'video_url': videoUrl,
      'preview_image': previewImage,
    };
  }

  // Recupera um trailer armazenado no SQLite.
  factory Trailer.fromMap(Map<String, dynamic> map) {
    return Trailer(
      id: map['id'] as int?,
      gameId: (map['game_id'] as num).toInt(),
      name: map['name'] ?? '',
      videoUrl: map['video_url'] ?? '',
      previewImage: map['preview_image'] ?? '',
    );
  }
}
