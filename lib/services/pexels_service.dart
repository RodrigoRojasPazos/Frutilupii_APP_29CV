import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class PexelsService {
  static const _baseUrl = 'https://api.pexels.com/v1/search';

  String get _apiKey => dotenv.env['PEXELS_API_KEY'] ?? '';

  static const _genreQueryMap = {
    'Action': 'action movie scene explosion',
    'Adventure': 'adventure landscape epic',
    'Animation': 'colorful animation cartoon',
    'Comedy': 'fun comedy cheerful',
    'Crime': 'dark city night noir',
    'Documentary': 'nature documentary landscape',
    'Drama': 'dramatic cinematic mood',
    'Family': 'family happy warm',
    'Fantasy': 'fantasy magical mystical',
    'History': 'historical ancient architecture',
    'Horror': 'horror dark scary atmosphere',
    'Music': 'music concert stage',
    'Mystery': 'mystery dark fog suspense',
    'Romance': 'romance love couple sunset',
    'Science Fiction': 'science fiction futuristic sci-fi',
    'TV Movie': 'cinema movie theater',
    'Thriller': 'thriller suspense tension',
    'War': 'war military battlefield',
    'Western': 'western desert cowboy',
  };

  Future<String?> getGenreBackground(List<String> genres) async {
    if (_apiKey.isEmpty) {
      debugPrint('Pexels: No API key configured');
      return null;
    }

    final query = _buildQuery(genres);
    debugPrint('Pexels: Buscando imagen para "$query"');

    try {
      final res = await http.get(
        Uri.parse('$_baseUrl?query=${Uri.encodeComponent(query)}&per_page=1&orientation=landscape'),
        headers: {'Authorization': _apiKey},
      );

      debugPrint('Pexels: status=${res.statusCode}');

      if (res.statusCode != 200) {
        debugPrint('Pexels: Error ${res.statusCode}: ${res.body}');
        return null;
      }

      final data = jsonDecode(res.body);
      final photos = data['photos'] as List?;

      if (photos == null || photos.isEmpty) {
        debugPrint('Pexels: Sin resultados para "$query"');
        return null;
      }

      final src = photos[0]['src'] as Map?;
      final url = src?['landscape'] ?? src?['large2x'] ?? src?['large'] ?? src?['original'];
      debugPrint('Pexels: Imagen encontrada: $url');
      return url;
    } catch (e) {
      debugPrint('Pexels: Error: $e');
      return null;
    }
  }

  String _buildQuery(List<String> genres) {
    for (final genre in genres) {
      if (_genreQueryMap.containsKey(genre)) {
        return _genreQueryMap[genre]!;
      }
    }
    return 'cinema movie film';
  }
}
