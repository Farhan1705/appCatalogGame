import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/game.dart';

class ApiService {
  static const String _baseUrl = 'https://free-to-play-games-database.p.rapidapi.com/api';
  static const Map<String, String> _headers = {
    'x-rapidapi-host': 'free-to-play-games-database.p.rapidapi.com',
    // 'x-rapidapi-key': apiRapidApiKey,
  };

  Future<List<Game>> getGames({
    String? platform,
    String? category,
    String? sortBy,
  }) async {
    try {
      final uri = Uri.parse('$_baseUrl/games').replace(
        queryParameters: {
          if (platform != null && platform != 'all') 'platform': platform,
          if (category != null && category != 'all') 'category': category,
          if (sortBy != null && sortBy != 'relevance') 'sort-by': sortBy,
        },
      );

      final response = await http.get(uri, headers: _headers);

      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        return data.map((json) => Game.fromJson(json)).toList();
      } else {
        throw Exception('Failed to load games: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }

  Future<Game> getGameById(int id) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/game?id=$id'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return Game.fromJson(data);
      } else {
        throw Exception('Failed to load game details');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }
}