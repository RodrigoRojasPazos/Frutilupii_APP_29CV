import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:frutilupii/presentation/resources/colors/color.dart';
import 'package:frutilupii/presentation/resources/styles/app_styles.dart';
import 'package:frutilupii/presentation/widgets/animated_favorite_button.dart';
import 'package:frutilupii/services/auth_service.dart';
import 'package:frutilupii/services/database_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

final _apiKey = dotenv.env['THE_MOVIEDB_KEY'] ?? '';
const _baseUrl = 'https://api.themoviedb.org/3';
const _imageUrl = 'https://image.tmdb.org/t/p/w185';
const _lang = 'es-MX';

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
      final uri = Uri.parse(
        '$_baseUrl${widget.endpoint}?api_key=$_apiKey&language=$_lang',
      );
      final res = await http.get(uri);
      final data = jsonDecode(res.body);
      if (mounted) {
        setState(() {
          _movies = data['results'] ?? [];
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _refresh() => _load();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBg,
      appBar: AppBar(
        backgroundColor: appBg,
        title: Text(
          widget.title,
          style: AppStyles.screenTitle.copyWith(fontSize: 20),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: appPrimary))
          : RefreshIndicator(
              color: appPrimary,
              onRefresh: _refresh,
              child: GridView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.6,
                ),
                itemCount: _movies.length,
                itemBuilder: (_, i) => _MovieGridCard(movie: _movies[i]),
              ),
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
        '$_baseUrl/discover/movie?api_key=$_apiKey&language=$_lang&with_genres=${widget.genreId}',
      );
      final res = await http.get(uri);
      final data = jsonDecode(res.body);
      if (mounted) {
        setState(() {
          _movies = data['results'] ?? [];
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _refresh() => _load();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBg,
      appBar: AppBar(
        backgroundColor: appBg,
        title: Text(
          widget.genreName,
          style: AppStyles.screenTitle.copyWith(fontSize: 20),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: appPrimary))
          : RefreshIndicator(
              color: appPrimary,
              onRefresh: _refresh,
              child: GridView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.6,
                ),
                itemCount: _movies.length,
                itemBuilder: (_, i) => _MovieGridCard(movie: _movies[i]),
              ),
            ),
    );
  }
}

class _MovieGridCard extends StatefulWidget {
  final Map movie;
  const _MovieGridCard({required this.movie});

  @override
  State<_MovieGridCard> createState() => _MovieGridCardState();
}

class _MovieGridCardState extends State<_MovieGridCard> {
  bool _isFavorite = false;
  int? _userId;

  @override
  void initState() {
    super.initState();
    _loadFavoriteStatus();
  }

  Future<void> _loadFavoriteStatus() async {
    final user = await AuthService().getCurrentUser();
    if (user == null) return;
    final uid = int.tryParse(user['id'].toString()) ?? 0;
    if (uid == 0) return;
    _userId = uid;
    final fav = await DatabaseService().isFavorite(widget.movie['id'], uid);
    if (mounted) setState(() => _isFavorite = fav);
  }

  Future<void> _toggleFav() async {
    if (_userId == null || _userId! <= 0) return;
    final db = DatabaseService();
    await db.toggleFavorite(
      widget.movie['id'],
      _userId!,
      movieData: widget.movie,
    );
    final now = await db.isFavorite(widget.movie['id'], _userId!);
    if (mounted) {
      setState(() => _isFavorite = now);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                now ? Icons.favorite : Icons.check_circle,
                color: Colors.white,
                size: 18,
              ),
              const SizedBox(width: 8),
              Text(now ? 'Añadido a favoritos' : 'Eliminado de favoritos'),
            ],
          ),
          backgroundColor: appInputBg,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.movie;
    final poster = m['poster_path'] != null
        ? '$_imageUrl${m['poster_path']}'
        : null;
    return GestureDetector(
      onTap: () => context.pushNamed('movie-detail', extra: m),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: poster != null
                      ? Image.network(
                          poster,
                          fit: BoxFit.cover,
                          width: double.infinity,
                        )
                      : Container(
                          color: appInputBg,
                          child: const Center(
                            child: Icon(Icons.movie, color: appTextDim),
                          ),
                        ),
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: AnimatedFavoriteButton(
                    isFavorite: _isFavorite,
                    onChanged: (_) => _toggleFav(),
                    size: 22,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            m['title'] ?? m['name'] ?? '',
            style: AppStyles.smallMuted,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
