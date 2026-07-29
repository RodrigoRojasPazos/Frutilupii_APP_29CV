import 'dart:convert';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:frutilupii/presentation/resources/colors/color.dart';
import 'package:frutilupii/presentation/resources/styles/app_styles.dart';
import 'package:frutilupii/presentation/widgets/animated_favorite_button.dart';
import 'package:frutilupii/services/database_service.dart';
import 'package:frutilupii/services/auth_service.dart';
import 'package:frutilupii/services/pdfshift_service.dart';
import 'package:frutilupii/services/pexels_service.dart';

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
  List _images = [];
  List _comments = [];
  bool _isLoading = true;
  bool _isFavorite = false;
  bool _isBookmarked = false;
  double _userRating = 0;
  int? _userId;
  final _commentController = TextEditingController();
  final _commentFocus = FocusNode();
  bool _isSaving = false;
  bool _isGeneratingPdf = false;
  bool _showTrailer = false;
  String? _pexelsBackground;
  Color _accent = appPrimary;
  YoutubePlayerController? _trailerController;
  final Set<int> _expandedComments = {};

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
        return Icon(icon, size: size, color: _accent);
      }),
    );
  }

  Widget _buildCommentCard(Map c, {bool expanded = false, int? index}) {
    final author = c['author'] ?? 'Anónimo';
    final content = c['content'] ?? '';
    final rating = (c['rating'] ?? 0).toDouble();
    final date = c['created_at']?.toString().substring(0, 10) ?? '';
    final isExpanded = index != null && _expandedComments.contains(index);
    final showFull = expanded || isExpanded;
    final longText = content.length > 100;

    return GestureDetector(
      onTap: longText && index != null
          ? () => setState(() {
                if (_expandedComments.contains(index)) {
                  _expandedComments.remove(index);
                } else {
                  _expandedComments.add(index);
                }
              })
          : null,
      child: Container(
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
              maxLines: showFull ? null : 3,
              overflow: showFull ? TextOverflow.visible : TextOverflow.ellipsis,
            ),
            if (longText && !showFull) ...[
              const SizedBox(height: 4),
              Text(
                'Toca para ver más',
                style: TextStyle(
                  color: _accent,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCastCard(Map c) {
    final photo = c['profile_path'] != null
        ? '$_imageUrl${c['profile_path']}'
        : null;

    return GestureDetector(
      onTap: () => _showActorDetail(c),
      child: SizedBox(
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
      ),
    );
  }

  void _showActorDetail(Map c) async {
    final id = c['id'];
    if (id == null) return;
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ActorDetailScreen(
          personId: id,
          actorName: c['name'] ?? '',
          image: c['profile_path'],
        ),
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
              children: [
                const Text('ver más', style: AppStyles.link),
                const SizedBox(width: 2),
                Icon(Icons.arrow_forward, color: _accent, size: 14),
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
          index: index,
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
                      return GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                          _showActorDetail(c);
                        },
                        child: Row(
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
                        ),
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
      _fetchImages(id);
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }

    _loadLocalComments(id);
    _loadPexelsBackground();
    _extractColors();
  }

  Future<void> _extractColors() async {
    try {
      final m = _details ?? widget.movie;
      final posterPath = m['poster_path'] as String?;
      if (posterPath == null) return;
      final url = 'https://image.tmdb.org/t/p/w300$posterPath';
      final response = await http.get(Uri.parse(url));
      if (response.statusCode != 200) return;
      final bytes = response.bodyBytes;
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      final image = frame.image;
      final byteData = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (byteData == null) return;
      final pixels = byteData.buffer.asUint8List();
      final w = image.width;
      final h = image.height;
      int rSum = 0, gSum = 0, bSum = 0, count = 0;
      for (int y = 0; y < h; y += (h / 15).ceil()) {
        for (int x = 0; x < w; x += (w / 10).ceil()) {
          final i = (y * w + x) * 4;
          final r = pixels[i];
          final g = pixels[i + 1];
          final b = pixels[i + 2];
          final brightness = (r * 299 + g * 587 + b * 114) / 1000;
          if (brightness > 30 && brightness < 220) {
            rSum += r;
            gSum += g;
            bSum += b;
            count++;
          }
        }
      }
      image.dispose();
      if (count == 0) return;
      final avgColor = Color.fromARGB(
        255,
        rSum ~/ count,
        gSum ~/ count,
        bSum ~/ count,
      );
      final hsl = HSLColor.fromColor(avgColor);
      final accent = hsl
          .withSaturation((hsl.saturation * 1.2).clamp(0.0, 1.0))
          .withLightness((hsl.lightness * 0.9).clamp(0.15, 0.75))
          .toColor();
      if (mounted) {
        setState(() {
          _accent = accent;
        });
      }
    } catch (_) {}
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

  Future<void> _loadPexelsBackground() async {
    try {
      final m = _details ?? widget.movie;
      final genres = (m['genres'] as List?)
              ?.map((g) => g is Map ? g['name'] as String : g.toString())
              .toList() ??
          [];
      final url = await PexelsService().getGenreBackground(genres);
      if (url != null && mounted) {
        setState(() => _pexelsBackground = url);
      }
    } catch (_) {}
  }

  Future<void> _fetchImages(int id) async {
    try {
      final uri = Uri.parse(
        '$_baseUrl/$_mediaType/$id/images?api_key=$_apiKey',
      );
      final res = await http.get(uri);
      debugPrint('Images: status=${res.statusCode}');
      final data = jsonDecode(res.body) as Map;
      final backdrops = data['backdrops'] as List? ?? [];
      debugPrint('Images: ${backdrops.length} backdrops found');
      if (backdrops.isNotEmpty && mounted) {
        setState(() => _images = backdrops.take(20).toList());
      }
    } catch (e) {
      debugPrint('Images error: $e');
    }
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

  Future<void> _downloadPdf() async {
    if (_isGeneratingPdf) return;
    setState(() => _isGeneratingPdf = true);
    _showSnack('Generando PDF...', icon: Icons.hourglass_empty);
    try {
      final m = _details ?? widget.movie;
      final pdfData = Map<String, dynamic>.from(m);
      pdfData['genres'] = (pdfData['genres'] as List?)
              ?.map((g) => g is Map ? g : {'name': g.toString()})
              .toList() ??
          [];
      final credits = _credits
          .map((c) => c is Map ? Map<String, dynamic>.from(c) : {})
          .toList();
      pdfData['cast'] = credits;
      final file = await PdfShiftService().generateMoviePdf(pdfData);
      final box = context.findRenderObject() as RenderBox?;
      await Share.shareXFiles(
        [XFile(file.path)],
        text: 'Ficha técnica: ${m['title'] ?? ''}',
        sharePositionOrigin: box!.localToGlobal(Offset.zero) & box.size,
      );
      _showSnack('PDF generado correctamente', icon: Icons.picture_as_pdf);
    } catch (e, s) {
      debugPrint('PDF ERROR: $e');
      debugPrint('PDF STACK: $s');
      _showSnack('Error: $e', icon: Icons.error_outline);
    } finally {
      if (mounted) setState(() => _isGeneratingPdf = false);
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

  void _showFullImage(String url) {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.black87,
        transitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (_, __, ___) => GestureDetector(
          onTap: () => Navigator.of(context).pop(),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: Center(
              child: InteractiveViewer(
                minScale: 0.5,
                maxScale: 4.0,
                child: Image.network(url, fit: BoxFit.contain),
              ),
            ),
          ),
        ),
      ),
    );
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
          ? Center(child: CircularProgressIndicator(color: _accent))
          : RefreshIndicator(
              color: _accent,
              onRefresh: _refreshAll,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverAppBar(
                    backgroundColor: appBg,
                    expandedHeight: 280,
                    pinned: true,
                    iconTheme: IconThemeData(color: _accent),
                    flexibleSpace: FlexibleSpaceBar(
                      background: Stack(
                        fit: StackFit.expand,
                        children: [
                          if (_pexelsBackground != null)
                            Image.network(_pexelsBackground!, fit: BoxFit.cover)
                          else if (backdrop != null)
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
                                        Icon(
                                          Icons.star,
                                          color: _accent,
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
                                                  color: _accent.withValues(alpha: 0.15),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                  border: Border.all(
                                                    color: _accent.withValues(alpha: 0.4),
                                                  ),
                                                ),
                                                child: Text(
                                                  g,
                                                  style: TextStyle(
                                                    color: _accent,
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
                                      ? _accent
                                      : appTextDim,
                                ),
                                onPressed: _toggleBookmark,
                              ),
                              const SizedBox(width: 4),
                              const Text(
                                'Guardar',
                                style: AppStyles.smallMuted,
                              ),
                              const SizedBox(width: 48),
                              IconButton(
                                icon: _isGeneratingPdf
                                    ? SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: _accent,
                                        ),
                                      )
                                    : Icon(
                                        Icons.picture_as_pdf,
                                        color: _accent,
                                      ),
                                onPressed: _isGeneratingPdf ? null : _downloadPdf,
                              ),
                              const SizedBox(width: 4),
                              const Text(
                                'PDF',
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
                                      ? _accent
                                      : appTextDim,
                                  size: 36,
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 20),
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
                                        color: _accent.withValues(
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
                            const SizedBox(height: 20),
                          ],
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
                          if (_images.isNotEmpty) ...[
                            const SizedBox(height: 20),
                            _buildSectionTitle('Galería'),
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 160,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: _images.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(width: 10),
                                itemBuilder: (_, i) {
                                  final img = _images[i] as Map;
                                  final filePath = img['file_path'] as String?;
                                  if (filePath == null) return const SizedBox();
                                  return GestureDetector(
                                    onTap: () => _showFullImage(
                                      'https://image.tmdb.org/t/p/original$filePath',
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Image.network(
                                        'https://image.tmdb.org/t/p/w500$filePath',
                                        width: 240,
                                        height: 160,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  );
                                },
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
                                    backgroundColor: _accent,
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

class ActorDetailScreen extends StatefulWidget {
  static const routeName = 'actor-detail';
  final int personId;
  final String actorName;
  final String? image;
  const ActorDetailScreen({super.key, required this.personId, required this.actorName, this.image});

  @override
  State<ActorDetailScreen> createState() => _ActorDetailScreenState();
}

class _ActorDetailScreenState extends State<ActorDetailScreen> {
  Map? _person;
  List _credits = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final results = await Future.wait([
        http.get(Uri.parse(
          'https://api.themoviedb.org/3/person/${widget.personId}?api_key=$_apiKey&language=es-ES',
        )),
        http.get(Uri.parse(
          'https://api.themoviedb.org/3/person/${widget.personId}/combined_credits?api_key=$_apiKey&language=es-ES',
        )),
      ]);
      if (mounted) {
        final personRes = results[0];
        final creditsRes = results[1];
        final personData = personRes.statusCode == 200 ? jsonDecode(personRes.body) : null;
        final creditsData = creditsRes.statusCode == 200 ? jsonDecode(creditsRes.body) as Map : null;
        final castList = creditsData?['cast'] as List? ?? [];
        castList.sort((a, b) {
          final dateA = (a['release_date'] ?? a['first_air_date'] ?? '').toString();
          final dateB = (b['release_date'] ?? b['first_air_date'] ?? '').toString();
          return dateB.compareTo(dateA);
        });
        setState(() {
          _person = personData;
          _credits = castList;
          _loading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final imgUrl = widget.image != null ? '$_imageUrl${widget.image}' : null;
    final name = _person?['name'] ?? widget.actorName;
    final bio = _person?['biography'] ?? '';
    final birthday = _person?['birthday'] ?? '';
    final deathday = _person?['deathday'];
    final place = _person?['place_of_birth'] ?? '';
    final knownFor = _person?['known_for_department'] ?? '';
    final popularity = _person?['popularity'] ?? 0;

    return Scaffold(
      backgroundColor: appBg,
      body: _loading
          ? Center(child: CircularProgressIndicator(color: appPrimary))
          : CustomScrollView(
              slivers: [
                SliverAppBar(
                  backgroundColor: appBg,
                  expandedHeight: 300,
                  pinned: true,
                  iconTheme: const IconThemeData(color: appPrimary),
                  flexibleSpace: FlexibleSpaceBar(
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (imgUrl != null)
                          Image.network(imgUrl, fit: BoxFit.cover)
                        else
                          Container(color: appInputBg),
                        Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [Colors.transparent, appBg],
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 16,
                          left: 16,
                          right: 16,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: AppStyles.screenTitle.copyWith(fontSize: 24),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                knownFor,
                                style: AppStyles.smallMuted.copyWith(fontSize: 13),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 12),
                        if (birthday.isNotEmpty)
                          _infoRow(Icons.cake_outlined, 'Nacimiento', deathday == null ? birthday : '$birthday  -  $deathday'),
                        if (place.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          _infoRow(Icons.location_on_outlined, 'Lugar', place),
                        ],
                        const SizedBox(height: 10),
                        _infoRow(Icons.star_outline, 'Popularidad', popularity.toStringAsFixed(0)),
                        if (bio.isNotEmpty) ...[
                          const SizedBox(height: 20),
                          Text(
                            'Biografía',
                            style: AppStyles.screenSubtitle.copyWith(fontSize: 16),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            bio,
                            style: AppStyles.smallMuted.copyWith(fontSize: 13, height: 1.5),
                          ),
                        ],
                        if (_credits.isNotEmpty) ...[
                          const SizedBox(height: 24),
                          Text(
                            'Filmografía',
                            style: AppStyles.screenTitle.copyWith(fontSize: 18),
                          ),
                          const SizedBox(height: 12),
                          ..._credits.map((c) => _buildFilmographyCard(c)),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildFilmographyCard(Map c) {
    final title = c['title'] ?? c['name'] ?? '';
    final character = c['character'] ?? '';
    final poster = c['poster_path'] != null
        ? '$_imageUrl${c['poster_path']}'
        : null;
    final date = (c['release_date'] ?? c['first_air_date'] ?? '').toString();
    final year = date.length >= 4 ? date.substring(0, 4) : '';
    final mediaType = c['media_type'] ?? '';
    final rating = (c['vote_average'] ?? 0).toDouble();

    return GestureDetector(
      onTap: () {
        final movie = Map<String, dynamic>.from(c);
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => MovieDetailScreen(movie: movie),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: poster != null
                  ? Image.network(poster, width: 60, height: 90, fit: BoxFit.cover)
                  : Container(
                      width: 60,
                      height: 90,
                      color: appInputBg,
                      child: const Icon(Icons.movie, color: appTextDim),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppStyles.screenSubtitle.copyWith(fontSize: 14),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (character.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      ' como $character',
                      style: AppStyles.smallMuted.copyWith(fontSize: 12, fontStyle: FontStyle.italic),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (year.isNotEmpty) ...[
                        Text(year, style: AppStyles.smallMuted.copyWith(fontSize: 11)),
                        const SizedBox(width: 8),
                      ],
                      if (mediaType.isNotEmpty)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: appPrimary.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            mediaType == 'movie' ? 'Película' : 'Serie',
                            style: TextStyle(color: appPrimary, fontSize: 10),
                          ),
                        ),
                      const SizedBox(width: 8),
                      if (rating > 0) ...[
                        Icon(Icons.star, color: appPrimary, size: 12),
                        const SizedBox(width: 2),
                        Text(rating.toStringAsFixed(1), style: AppStyles.smallMuted.copyWith(fontSize: 11)),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: appPrimary, size: 18),
        const SizedBox(width: 8),
        Text('$label: ', style: AppStyles.screenSubtitle.copyWith(fontSize: 13)),
        Expanded(
          child: Text(
            value,
            style: AppStyles.smallMuted.copyWith(fontSize: 13),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
