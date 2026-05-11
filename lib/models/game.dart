class Game {
  final int id;
  final String title;
  final String thumbnail;
  final String shortDescription;
  final String genre;
  final String platform;
  final String publisher;
  final String developer;
  final String releaseDate;
  final String? gameUrl;
  final Map<String, dynamic>? minimumSystemRequirements;

  Game({
    required this.id,
    required this.title,
    required this.thumbnail,
    required this.shortDescription,
    required this.genre,
    required this.platform,
    required this.publisher,
    required this.developer,
    required this.releaseDate,
    this.gameUrl,
    this.minimumSystemRequirements,
  });

  factory Game.fromJson(Map<String, dynamic> json) {
    return Game(
      id: json['id'] ?? 0,
      title: json['title'] ?? 'Unknown Title',
      thumbnail: json['thumbnail'] ?? '',
      shortDescription: json['short_description'] ?? 'No description available',
      genre: json['genre'] ?? 'Unknown',
      platform: json['platform'] ?? 'Unknown',
      publisher: json['publisher'] ?? 'Unknown',
      developer: json['developer'] ?? 'Unknown',
      releaseDate: json['release_date'] ?? 'Unknown',
      gameUrl: json['game_url'],
      minimumSystemRequirements: json['minimum_system_requirements'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'thumbnail': thumbnail,
      'short_description': shortDescription,
      'genre': genre,
      'platform': platform,
      'publisher': publisher,
      'developer': developer,
      'release_date': releaseDate,
      'game_url': gameUrl,
      'minimum_system_requirements': minimumSystemRequirements,
    };
  }
}