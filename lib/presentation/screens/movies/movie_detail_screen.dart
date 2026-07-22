import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:frutilupii/presentation/resources/colors/color.dart';
import 'package:frutilupii/presentation/resources/styles/app_styles.dart';
import 'package:frutilupii/presentation/widgets/animated_favorite_button.dart';
import 'package:frutilupii/services/database_service.dart';
import 'package:frutilupii/services/auth_service.dart';

final _apiKey = dotenv.env['THE_MOVIEDB_KEY'] ?? '';
const _baseUrl = 'https://api.themoviedb.org/3';
const _imageUrl = 'https://image.tmdb.org/t/p/w300';
const _backdropUrl = 'https://image.tmdb.org/t/p/w780';
const _lang = 'es-MX';

class MovieDetailScreen extends StatefulWidget {
  static const name = 'movie-detail';
  final Map movie;
  const MovieDetailScreen({super.key, required this.movie});

  @override
  State<MovieDetailScreen> createState() => _MovieDetailScreenState();
}

class _MovieDetailScreenState extends State<MovieDetailScreen> {
  Map? _details;
  List _credits = [];
  List _videos = [];
  List _comments = [];
  bool _isLoading = true;
  bool _isFavorite = false;
  bool _isBookmarked = false;
  double _userRating = 0;
  int? _userId;
  final _commentController = TextEditingController();
  final _commentFocus = FocusNode();
  bool _isSaving = false;
  bool _showTrailer = false;
  YoutubePlayerController? _trailerController;

  bool get _isSeries =>
      widget.movie['title'] == null && widget.movie['name'] != null;
  String get _mediaType => _isSeries ? 'tv' : 'movie';

  Widget _ratingStars(double rating, {double size = 12}) {
    final normalized = rating.clamp(0, 5).toDouble();
    final fullStars = normalized.floor();
    final hasHalfStar = normalized - fullStars >= 0.25 && normalized - fullStars < 0.75;
    return Row(
      children: List.generate(5, (index) {
        final icon = index < fullStars
            ? Icons.star
            : index == fullStars && hasHalfStar
                ? Icons.star_half
                : Icons.star_border;
        return Icon(icon, size: size, color: appPrimary);
      }),
    );
  }

  Widget _buildCommentCard(Map c, {bool expanded = false}) {
    final author = c['author'] ?? 'Anónimo';
    final content = c['content'] ?? '';
    final rating = (c['rating'] ?? 0).toDouble();
    final date = c['created_at']?.toString().substring(0, 10) ?? '';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: appInputBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: appPrimary,
                child: Text(
                  author.toString()[0].toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  author.toString(),
                  style: AppStyles.screenSubtitle.copyWith(fontSize: 12),
                ),
              ),
              Text(
                date,
                style: AppStyles.smallMuted.copyWith(fontSize: 10),
              ),
            ],
          ),
          if (rating > 0) ...[
            const SizedBox(height: 4),
            _ratingStars(rating),
          ],
          const SizedBox(height: 6),
          Text(
            content,
            style: AppStyles.smallMuted.copyWith(fontSize: 12),
            maxLines: expanded ? null : 3,
            overflow: expanded ? TextOverflow.visible : TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildCastCard(Map c) {
    final photo = c['profile_path'] != null
        ? '$_imageUrl${c['profile_path']}'
        : null;

    return SizedBox(
      width: 70,
      child: Column(
        children: [
          CircleAvatar(
            radius: 30,
            backgroundImage: photo != null ? NetworkImage(photo) : null,
            backgroundColor: appInputBg,
            child: photo == null
                ? const Icon(Icons.person, color: appTextDim)
                : null,
          ),
          const SizedBox(height: 4),
          Text(
            c['name'] ?? '',
            style: AppStyles.smallMuted,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, {VoidCallback? onSeeAll}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: AppStyles.screenTitle.copyWith(fontSize: 18),
        ),
        if (onSeeAll != null)
          GestureDetector(
            onTap: onSeeAll,
            child: Row(
              children: const [
                Text('ver más', style: AppStyles.link),
                SizedBox(width: 2),
                Icon(Icons.arrow_forward, color: appPrimary, size: 14),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildCommentsList({bool expanded = false}) {
    final visibleCount = expanded ? _comments.length : (_comments.length > 6 ? 6 : _comments.length);
    if (_comments.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 12),
        child: Text(
          'No hay comentarios aún. ¡Sé el primero!',
          style: AppStyles.smallMuted,
        ),
      );
    }

    return Column(
      children: List.generate(
        visibleCount,
        (index) => _buildCommentCard(
          Map<String, dynamic>.from(_comments[index] as Map),
          expanded: expanded,
        ),
      ),
    );
  }

  void _showAllComments() {
    if (_comments.isEmpty) return;
    final pages = <List<Map<String, dynamic>>>[];
    for (var i = 0; i < _comments.length; i += 6) {
      pages.add(
        _comments
            .skip(i)
            .take(6)
            .map((comment) => Map<String, dynamic>.from(comment as Map))
            .toList(),
      );
    }
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: appBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return DefaultTabController(
          length: pages.length,
          child: SafeArea(
            child: SizedBox(
              height: MediaQuery.of(context).size.height * 0.88,
              child: Column(
                children: [
                  const SizedBox(height: 12),
                  Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: appTextDim,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Comentarios',
                          style: AppStyles.screenTitle.copyWith(fontSize: 18),
                        ),
                        Text(
                          '${_comments.length} comentarios',
                          style: AppStyles.smallMuted,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (pages.length > 1)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: TabBar(
                        isScrollable: true,
                        labelColor: appPrimary,
                        unselectedLabelColor: appTextDim,
                        indicatorColor: appPrimary,
                        tabs: List.generate(
                          pages.length,
                          (index) => Tab(text: '${index + 1}'),
                        ),
                      ),
                    ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: TabBarView(
                      children: List.generate(
                        pages.length,
                        (pageIndex) => ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                          itemCount: pages[pageIndex].length,
                          itemBuilder: (_, index) => _buildCommentCard(
                            pages[pageIndex][index],
                            expanded: true,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showAllCast() {
    if (_credits.isEmpty) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: appBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.82,
            child: Column(
              children: [
                const SizedBox(height: 12),
                Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: appTextDim,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Reparto',
                        style: AppStyles.screenTitle.copyWith(fontSize: 18),
                      ),
                      Text(
                        '${_credits.length} personas',
                        style: AppStyles.smallMuted,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    scrollDirection: Axis.vertical,
                    itemCount: _credits.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, index) {
                      final c = Map<String, dynamic>.from(_credits[index] as Map);
                      return Row(
                        children: [
                          _buildCastCard(c),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  c['name'] ?? '',
                                  style: AppStyles.screenSubtitle,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  c['character'] ?? '',
                                  style: AppStyles.smallMuted,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _refreshAll() => _loadAll(showLoading: false);

  @override
  void dispose() {
    _commentController.dispose();
    _commentFocus.dispose();
    _trailerController?.close();
    super.dispose();
  }

  Map _normalizeDetails(Map? data) {
    if (data == null || data['status_code'] != null) {
      final fallback = Map<String, dynamic>.from(widget.movie);
      if (_isSeries && fallback['title'] == null && fallback['name'] != null) {
        fallback['title'] = fallback['name'];
        fallback['release_date'] = fallback['first_air_date'];
      }
      return fallback;
    }
    if (!_isSeries) return data;
    return {
      ...data,
      'title': data['name'],
      'release_date': data['first_air_date'],
    };
  }

  Future<void> _loadAll({bool showLoading = true}) async {
    final id = widget.movie['id'];
    if (id == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }

    final user = await AuthService().getCurrentUser();
    final uid = user != null ? int.tryParse(user['id'].toString()) ?? 0 : 0;
    _userId = uid;

    if (mounted && showLoading) {
      setState(() => _isLoading = true);
    }

    if (uid > 0) {
      try {
        final db = DatabaseService();
        final results = await Future.wait([
          db.isFavorite(id, uid),
          db.isBookmarked(id, uid),
          db.getRating(id, uid),
        ]);
        if (mounted) {
          setState(() {
            _isFavorite = results[0] as bool;
            _isBookmarked = results[1] as bool;
            _userRating = (results[2] as double?) ?? 0;
            _isLoading = false;
          });
        }
      } catch (_) {
        // DB error — show content anyway
      }
    }

    try {
      final results = await Future.wait([
        _fetch('/$_mediaType/$id'),
        _fetch('/$_mediaType/$id/credits'),
        _fetchVideos(id),
        _fetch('/$_mediaType/$id/reviews'),
      ]);
      if (mounted) {
        setState(() {
          _details = _normalizeDetails(results[0] as Map?);
          _credits = (results[1]['cast'] as List?)?.take(10).toList() ?? [];
          _videos = (results[2]['results'] as List?) ?? [];
          _comments = (results[3]['results'] as List?) ?? [];
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }

    _loadLocalComments(id);
  }

  Future<void> _loadLocalComments(int movieId) async {
    try {
      final db = DatabaseService();
      final local = await db.getReviews(movieId);
      if (local.isNotEmpty && mounted) {
        setState(() {
          for (final r in local) {
            _comments.add({
              'author': r['user_id'].toString(),
              'content': r['comment'],
              'created_at': r['created_at'],
              'rating': r['rating'],
            });
          }
        });
      }
    } catch (_) {}
  }

  Future<Map> _fetch(String endpoint) async {
    final uri = Uri.parse(
      '$_baseUrl$endpoint?api_key=$_apiKey&language=$_lang',
    );
    final res = await http.get(uri);
    return jsonDecode(res.body);
  }

  Future<Map> _fetchVideos(int mediaId) async {
    final es = Uri.parse(
      '$_baseUrl/$_mediaType/$mediaId/videos?api_key=$_apiKey&language=es-MX',
    );
    final res = await http.get(es);
    final data = jsonDecode(res.body) as Map;
    final results = data['results'] as List? ?? [];
    if (results.isNotEmpty) return data;
    final en = Uri.parse(
      '$_baseUrl/$_mediaType/$mediaId/videos?api_key=$_apiKey',
    );
    final res2 = await http.get(en);
    return jsonDecode(res2.body);
  }

  void _showSnack(String msg, {IconData icon = Icons.check_circle}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(width: 8),
            Expanded(child: Text(msg)),
          ],
        ),
        backgroundColor: appInputBg,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 20),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _toggleFavorite() async {
    if (_userId == null || _userId! <= 0) {
      _showSnack(
        'Inicia sesión para marcar favoritos',
        icon: Icons.info_outline,
      );
      return;
    }
    final db = DatabaseService();
    final id = widget.movie['id'];
    final movieData = _details ?? widget.movie;
    await db.toggleFavorite(id, _userId!, movieData: movieData);
    final nowFav = await db.isFavorite(id, _userId!);
    setState(() => _isFavorite = nowFav);
    if (nowFav) {
      _showSnack('Añadido a favoritos', icon: Icons.favorite);
    } else {
      _showSnack('Eliminado de favoritos');
    }
  }

  Future<void> _toggleBookmark() async {
    if (_userId == null || _userId! <= 0) {
      _showSnack(
        'Inicia sesión para guardar películas',
        icon: Icons.info_outline,
      );
      return;
    }
    final db = DatabaseService();
    final id = widget.movie['id'];
    final movieData = _details ?? widget.movie;
    await db.toggleBookmark(id, _userId!, movieData: movieData);
    final nowBm = await db.isBookmarked(id, _userId!);
    setState(() => _isBookmarked = nowBm);
    if (nowBm) {
      _showSnack('Película guardada', icon: Icons.bookmark);
    } else {
      _showSnack('Eliminada de guardados');
    }
  }

  Future<void> _setRating(double rating) async {
    if (_userId == null || _userId! <= 0) return;
    setState(() => _userRating = rating);
    final db = DatabaseService();
    await db.setRating(widget.movie['id'], _userId!, rating);
    _showSnack('Calificación guardada', icon: Icons.star);
  }

  Future<void> _addComment() async {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;
    if (_userId == null || _userId! <= 0) {
      _showSnack('Inicia sesión para comentar', icon: Icons.info_outline);
      return;
    }
    setState(() => _isSaving = true);
    try {
      final db = DatabaseService();
      await db.insertReview({
        'movie_id': widget.movie['id'],
        'user_id': _userId,
        'comment': text,
        'rating': _userRating,
        'created_at': DateTime.now().toIso8601String(),
      });
      final user = await AuthService().getCurrentUser();
      setState(() {
        _comments.add({
          'author': user?['nombre'] ?? 'Usuario',
          'content': text,
          'created_at': DateTime.now().toIso8601String(),
          'rating': _userRating,
        });
        _commentController.clear();
      });
      _showSnack('Comentario agregado');
    } finally {
      setState(() => _isSaving = false);
    }
  }

  void _openTrailer(String key) {
    if (_showTrailer) {
      _trailerController?.close();
      _trailerController = null;
      setState(() => _showTrailer = false);
      return;
    }
    final controller = YoutubePlayerController.fromVideoId(
      videoId: key,
      autoPlay: true,
    );
    setState(() {
      _trailerController = controller;
      _showTrailer = true;
    });
  }

  String? get _trailerKey {
    if (_videos.isEmpty) return null;
    final trailer = _videos.cast<Map>().firstWhere(
      (v) => v['type'] == 'Trailer' && v['site'] == 'YouTube',
      orElse: () => <String, dynamic>{},
    );
    return trailer['key'] as String?;
  }

  @override
  Widget build(BuildContext context) {
    final m = _details ?? widget.movie;
    final backdrop = m['backdrop_path'] != null
        ? '$_backdropUrl${m['backdrop_path']}'
        : null;
    final poster = m['poster_path'] != null
        ? '$_imageUrl${m['poster_path']}'
        : null;
    final genres =
        (m['genres'] as List?)?.map((g) => g['name'] as String).toList() ?? [];
    final trailerKey = _trailerKey;

    return Scaffold(
      backgroundColor: appBg,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: appPrimary))
          : RefreshIndicator(
              color: appPrimary,
              onRefresh: _refreshAll,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverAppBar(
                    backgroundColor: appBg,
                    expandedHeight: 280,
                    pinned: true,
                    iconTheme: const IconThemeData(color: appPrimary),
                    flexibleSpace: FlexibleSpaceBar(
                      background: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (backdrop != null)
                            Image.network(backdrop, fit: BoxFit.cover)
                          else
                            Container(color: appInputBg),
                          Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                colors: [Colors.transparent, appBg],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: poster != null
                                    ? Image.network(
                                        poster,
                                        width: 120,
                                        height: 180,
                                        fit: BoxFit.cover,
                                      )
                                    : Container(
                                        width: 120,
                                        height: 180,
                                        color: appInputBg,
                                      ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      m['title'] ?? '',
                                      style: AppStyles.screenTitle.copyWith(
                                        fontSize: 20,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.star,
                                          color: appPrimary,
                                          size: 18,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          (m['vote_average'] ?? 0)
                                              .toStringAsFixed(1),
                                          style: AppStyles.link.copyWith(
                                            fontSize: 16,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Text(
                                          m['release_date']
                                                  ?.toString()
                                                  .substring(0, 4) ??
                                              '',
                                          style: AppStyles.mutedText,
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    if (genres.isNotEmpty)
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        children: genres
                                            .map(
                                              (g) => Container(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 3,
                                                    ),
                                                decoration: BoxDecoration(
                                                  color: appInputBg,
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  border: Border.all(
                                                    color: appFieldBorder,
                                                  ),
                                                ),
                                                child: Text(
                                                  g,
                                                  style: const TextStyle(
                                                    color: appTextMuted,
                                                    fontSize: 11,
                                                  ),
                                                ),
                                              ),
                                            )
                                            .toList(),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AnimatedFavoriteButton(
                                isFavorite: _isFavorite,
                                onChanged: (_) => _toggleFavorite(),
                                size: 28,
                              ),
                              const SizedBox(width: 4),
                              const Text(
                                'Favorito',
                                style: AppStyles.smallMuted,
                              ),
                              const SizedBox(width: 48),
                              IconButton(
                                icon: Icon(
                                  _isBookmarked
                                      ? Icons.bookmark
                                      : Icons.bookmark_border,
                                  color: _isBookmarked
                                      ? appPrimary
                                      : appTextDim,
                                ),
                                onPressed: _toggleBookmark,
                              ),
                              const SizedBox(width: 4),
                              const Text(
                                'Guardar',
                                style: AppStyles.smallMuted,
                              ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          Text(
                            m['overview'] ?? '',
                            style: AppStyles.screenSubtitle.copyWith(
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            'Tu calificación',
                            style: AppStyles.screenTitle.copyWith(fontSize: 16),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: List.generate(5, (i) {
                              final starVal = (i + 1).toDouble();
                              return GestureDetector(
                                onTap: () => _setRating(starVal),
                                child: Icon(
                                  i < _userRating.round()
                                      ? Icons.star
                                      : Icons.star_border,
                                  color: i < _userRating.round()
                                      ? appPrimary
                                      : appTextDim,
                                  size: 36,
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 20),
                          if (_credits.isNotEmpty) ...[
                            _buildSectionTitle(
                              'Reparto',
                              onSeeAll: _credits.length > 6 ? _showAllCast : null,
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 100,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: _credits.length > 6 ? 6 : _credits.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(width: 12),
                                itemBuilder: (_, i) {
                                  final c = Map<String, dynamic>.from(_credits[i] as Map);
                                  return _buildCastCard(c);
                                },
                              ),
                            ),
                            const SizedBox(height: 20),
                          ],
                          if (trailerKey != null) ...[
                            Text(
                              'Trailer',
                              style: AppStyles.screenTitle.copyWith(
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 12),
                            if (_showTrailer)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: AspectRatio(
                                  aspectRatio: 16 / 9,
                                  child: Stack(
                                    children: [
                                      YoutubePlayer(
                                        controller: _trailerController!,
                                      ),
                                      Positioned(
                                        top: 4,
                                        right: 4,
                                        child: IconButton(
                                          icon: const Icon(
                                            Icons.close,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                          onPressed: () =>
                                              _openTrailer(trailerKey),
                                          style: IconButton.styleFrom(
                                            backgroundColor: Colors.black54,
                                            padding: const EdgeInsets.all(4),
                                            minimumSize: const Size(32, 32),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            else
                              GestureDetector(
                                onTap: () => _openTrailer(trailerKey),
                                child: Container(
                                  height: 200,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    color: appInputBg,
                                    image: DecorationImage(
                                      image: NetworkImage(
                                        'https://img.youtube.com/vi/$trailerKey/maxresdefault.jpg',
                                      ),
                                      fit: BoxFit.cover,
                                      onError: (_, _) {},
                                    ),
                                  ),
                                  child: Center(
                                    child: Container(
                                      width: 56,
                                      height: 56,
                                      decoration: BoxDecoration(
                                        color: appPrimary.withValues(
                                          alpha: 0.9,
                                        ),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.play_arrow,
                                        color: Colors.white,
                                        size: 32,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                          const SizedBox(height: 20),
                          _buildSectionTitle(
                            'Comentarios',
                            onSeeAll: _comments.length > 6 ? _showAllComments : null,
                          ),
                          const SizedBox(height: 12),
                          _buildCommentsList(),
                          const SizedBox(height: 12),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _commentController,
                                  focusNode: _commentFocus,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 13,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'Escribe un comentario...',
                                    hintStyle: const TextStyle(
                                      color: appTextLight,
                                      fontSize: 13,
                                    ),
                                    filled: true,
                                    fillColor: appInputBg,
                                    contentPadding: const EdgeInsets.fromLTRB(
                                      14,
                                      12,
                                      14,
                                      12,
                                    ),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                  maxLines: 3,
                                  minLines: 1,
                                ),
                              ),
                              const SizedBox(width: 8),
                              SizedBox(
                                height: 44,
                                child: ElevatedButton(
                                  onPressed: _isSaving ? null : _addComment,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: appPrimary,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  child: _isSaving
                                      ? const SizedBox(
                                          width: 18,
                                          height: 18,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.send,
                                          color: Colors.white,
                                          size: 20,
                                        ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 40),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
