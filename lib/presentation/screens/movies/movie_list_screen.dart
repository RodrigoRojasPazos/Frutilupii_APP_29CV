import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:frutilupii/presentation/resources/colors/color.dart';
import 'package:frutilupii/presentation/resources/styles/app_styles.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

final _apiKey = dotenv.env['THE_MOVIEDB_KEY'] ?? '';
const _baseUrl  = 'https://api.themoviedb.org/3';
const _imageUrl = 'https://image.tmdb.org/t/p/w500';
const _lang     = 'es-MX';

class MovieListScreen extends StatefulWidget {
  static const name = 'movie_list_screen';

  final String title;
  final String endpoint;

  const MovieListScreen({
    super.key,
    required this.title,
    required this.endpoint,
  });

  @override
  State<MovieListScreen> createState() => _MovieListScreenState();
}

class _MovieListScreenState extends State<MovieListScreen> {
  List _movies = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final uri = Uri.parse('$_baseUrl${widget.endpoint}?api_key=$_apiKey&language=$_lang');
      final res = await http.get(uri);
      final data = jsonDecode(res.body);
      setState(() {
        _movies = data['results'] ?? [];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBg,
      appBar: AppBar(
        backgroundColor: appBg,
        title: Text(widget.title, style: AppStyles.screenTitle.copyWith(fontSize: 20)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: appPrimary))
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.6,
              ),
              itemCount: _movies.length,
              itemBuilder: (_, i) {
                final m = _movies[i];
                final poster = m['poster_path'] != null ? '$_imageUrl${m['poster_path']}' : null;
                return GestureDetector(
                  onTap: () {},
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: poster != null
                        ? Image.network(poster, fit: BoxFit.cover)
                        : Container(color: appInputBg),
                  ),
                );
              },
            ),
    );
  }
}

class CategoryMoviesScreen extends StatefulWidget {
  static const name = 'category_movies_screen';

  final int genreId;
  final String genreName;

  const CategoryMoviesScreen({
    super.key,
    required this.genreId,
    required this.genreName,
  });

  @override
  State<CategoryMoviesScreen> createState() => _CategoryMoviesScreenState();
}

class _CategoryMoviesScreenState extends State<CategoryMoviesScreen> {
  List _movies = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final uri = Uri.parse(
          '$_baseUrl/discover/movie?api_key=$_apiKey&language=$_lang&with_genres=${widget.genreId}');
      final res = await http.get(uri);
      final data = jsonDecode(res.body);
      setState(() {
        _movies = data['results'] ?? [];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBg,
      appBar: AppBar(
        backgroundColor: appBg,
        title: Text(widget.genreName, style: AppStyles.screenTitle.copyWith(fontSize: 20)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: appPrimary))
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.6,
              ),
              itemCount: _movies.length,
              itemBuilder: (_, i) {
                final m = _movies[i];
                final poster = m['poster_path'] != null ? '$_imageUrl${m['poster_path']}' : null;
                return GestureDetector(
                  onTap: () {},
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: poster != null
                        ? Image.network(poster, fit: BoxFit.cover)
                        : Container(color: appInputBg),
                  ),
                );
              },
            ),
    );
  }
}
