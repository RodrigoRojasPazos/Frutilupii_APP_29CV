import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:frutilupii/presentation/resources/colors/color.dart';
import 'package:frutilupii/presentation/resources/styles/app_styles.dart';
import 'package:frutilupii/presentation/screens/bookmarks/bookmarks_screen.dart';
import 'package:frutilupii/presentation/screens/movies/movie_list_screen.dart';
import 'package:frutilupii/presentation/screens/auth/login_screen.dart';
import 'package:frutilupii/presentation/widgets/custom_navbar.dart';
import 'package:frutilupii/presentation/widgets/offline_state_view.dart';
import 'package:frutilupii/services/auth_service.dart';
import 'package:frutilupii/services/database_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

final _apiKey = dotenv.env['THE_MOVIEDB_KEY'] ?? '';
const _baseUrl = 'https://api.themoviedb.org/3';
const _imageUrl = 'https://image.tmdb.org/t/p/w185';
const _backdropUrl = 'https://image.tmdb.org/t/p/w780';
const _lang = 'es-MX';

class HomeScreen extends StatefulWidget {
  static const name = 'home_screen';
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List _trending = [];
  List _topRated = [];
  List _popular = [];
  List _upcoming = [];
  List _genres = [];
  List _series = [];
  List<Map<String, dynamic>> _reviews = [];
  bool _isLoading = true;
  bool _isOffline = false;
  String _offlineMessage =
      'No podemos cargar las últimas reseñas de películas sin internet. ¡Lo sentimos mucho!';
  int _selectedTab = 0;
  int _bookmarksKey = 0;
  int _favoritesKey = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      if (mounted) {
        setState(() {
          _isLoading = true;
          _isOffline = false;
        });
      }

      final rng = Random();
      final results = await Future.wait([
        _fetch('/trending/movie/week', page: rng.nextInt(5) + 1),
        _fetch('/movie/top_rated', page: rng.nextInt(20) + 1),
        _fetch('/movie/popular', page: rng.nextInt(20) + 1),
        _fetch('/movie/now_playing', page: rng.nextInt(10) + 1),
        _fetch('/movie/upcoming', page: rng.nextInt(5) + 1),
        _fetch('/genre/movie/list'),
        _fetch('/tv/popular', page: rng.nextInt(10) + 1),
      ]);

      setState(() {
        _trending = results[0]['results'] ?? [];
        _topRated = results[1]['results'] ?? [];
        _popular = results[2]['results'] ?? [];
        _upcoming = results[4]['results'] ?? [];
        _genres = results[5]['genres'] ?? [];
        _series = results[6]['results'] ?? [];
        _isLoading = false;
        _isOffline = false;
      });

      unawaited(
        _loadRealReviews(
          rng,
          results[0]['results'] ?? [],
          results[1]['results'] ?? [],
          results[2]['results'] ?? [],
          results[3]['results'] ?? [],
          results[4]['results'] ?? [],
          results[6]['results'] ?? [],
        ).then((reviews) {
          if (!mounted) return;
          setState(() => _reviews = reviews);
        }),
      );
    } catch (e) {
      debugPrint('Error en _loadData: $e');
      final errorStatusCode = e is _ApiHttpException ? e.statusCode : null;
      final message = errorStatusCode == 404
          ? 'No encontramos el contenido que estás buscando. Revisa la ruta o vuelve a intentar.'
          : errorStatusCode == 500
          ? 'El servidor tuvo un problema al responder. Intenta nuevamente en unos minutos.'
          : _isNetworkError(e)
          ? 'No podemos cargar las últimas reseñas de películas sin internet. ¡Lo sentimos mucho!'
          : 'No pudimos cargar el contenido en este momento. Intenta nuevamente.';
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isOffline = true;
          _offlineStatusCode = errorStatusCode;
          _offlineMessage = message;
        });
      }
    }
  }

  Future<List<Map<String, dynamic>>> _loadRealReviews(
    Random rng,
    List trending,
    List topRated,
    List popular,
    List upcoming,
    List nowPlaying,
    List series,
  ) async {
    final candidates = <Map<String, dynamic>>[
      ...trending.cast<Map>().map((m) => Map<String, dynamic>.from(m)),
      ...topRated.cast<Map>().map((m) => Map<String, dynamic>.from(m)),
      ...popular.cast<Map>().map((m) => Map<String, dynamic>.from(m)),
      ...upcoming.cast<Map>().map((m) => Map<String, dynamic>.from(m)),
      ...nowPlaying.cast<Map>().map((m) => Map<String, dynamic>.from(m)),
      ...series.cast<Map>().map((m) => Map<String, dynamic>.from(m)),
    ].where((movie) => movie['id'] != null).toList();

    candidates.shuffle(rng);

    final reviews = <Map<String, dynamic>>[];
    final seenReviewIds = <int>{};

    final tasks = candidates.take(12).map((movie) async {
      final movieId = movie['id'];
      final mediaType = movie['title'] == null && movie['name'] != null
          ? 'tv'
          : 'movie';

      try {
        final data = await _fetch('/$mediaType/$movieId/reviews', page: 1);
        final results = (data['results'] as List?) ?? [];
        if (results.isEmpty) return <Map<String, dynamic>>[];

        final shuffledResults = List<Map>.from(results.cast<Map>())..shuffle(rng);
        return shuffledResults.take(1).map((review) {
          final reviewId = review['id'];
          final numericReviewId = reviewId is int ? reviewId : reviewId.hashCode;
          if (seenReviewIds.contains(numericReviewId)) {
            return <String, dynamic>{};
          }
          seenReviewIds.add(numericReviewId);
          return {
            ...Map<String, dynamic>.from(review),
            'movie_title': movie['title'] ?? movie['name'] ?? review['media_title'] ?? '',
            'movie_poster': movie['poster_path'] ?? movie['backdrop_path'],
          };
        }).where((review) => review.isNotEmpty).toList();
      } catch (_) {
        return <Map<String, dynamic>>[];
      }
    }).toList();

    for (final chunk in await Future.wait(tasks)) {
      reviews.addAll(chunk);
      if (reviews.length >= 24) break;
    }

    return reviews;
  }

  void _showAllReviews() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: appBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        final pages = <List<Map<String, dynamic>>>[];
        for (var index = 0; index < _reviews.length; index += 6) {
          pages.add(_reviews.skip(index).take(6).toList());
        }

        return SafeArea(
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
                        '${_reviews.length} reseñas',
                        style: AppStyles.smallMuted,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                if (pages.length > 1)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: DefaultTabController(
                      length: pages.length,
                      child: Builder(
                        builder: (context) => Column(
                          children: [
                            TabBar(
                              isScrollable: true,
                              labelColor: appPrimary,
                              unselectedLabelColor: appTextDim,
                              indicatorColor: appPrimary,
                              tabs: List.generate(
                                pages.length,
                                (index) => Tab(text: 'Página ${index + 1}'),
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              height: MediaQuery.of(context).size.height * 0.68,
                              child: TabBarView(
                                children: List.generate(
                                  pages.length,
                                  (pageIndex) => _ReviewsList(
                                    items: pages[pageIndex],
                                    scrollable: true,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: _ReviewsList(items: _reviews, scrollable: true),
                  ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }

  bool _isNetworkError(Object error) {
    final text = error.toString().toLowerCase();
    return text.contains('socketexception') ||
        text.contains('clientexception') ||
        text.contains('failed host lookup') ||
        text.contains('failed to fetch') ||
        text.contains('network is unreachable') ||
        text.contains('connection refused');
  }

  int? _offlineStatusCode;

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: appInputBg,
        title: const Text(
          'Cerrar sesión',
          style: TextStyle(color: Colors.white),
        ),
        content: const Text(
          '¿Estás seguro de que quieres cerrar sesión?',
          style: TextStyle(color: appTextMuted),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancelar', style: TextStyle(color: appTextDim)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              await AuthService().signOut();
              if (!ctx.mounted) return;
              GoRouter.of(ctx).goNamed(LoginScreen.name);
            },
            child: const Text(
              'Cerrar sesión',
              style: TextStyle(color: appPrimary),
            ),
          ),
        ],
      ),
    );
  }

  Future<Map> _fetch(String endpoint, {int? page}) async {
    var url = '$_baseUrl$endpoint?api_key=$_apiKey&language=$_lang';
    if (page != null) url += '&page=$page';
    final uri = Uri.parse(url);
    final res = await http.get(uri);
    if (res.statusCode != 200) {
      debugPrint('HTTP ${res.statusCode} para $endpoint: ${res.body}');
      throw _ApiHttpException(res.statusCode, endpoint, res.body);
    }
    return jsonDecode(res.body);
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    if (_isOffline) {
      return Scaffold(
        backgroundColor: appBg,
        body: OfflineStateView(
          statusCode: _offlineStatusCode,
          message: _offlineMessage,
          onRetry: _loadData,
          onSavedReviews: () => context.goNamed(BookmarksScreen.name),
        ),
      );
    }

    return Scaffold(
      backgroundColor: appBg,
      body: SafeArea(
        child: IndexedStack(
          index: _selectedTab,
          children: [
            _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: appPrimary),
                  )
                : _buildHomeTab(context, screenHeight),
            _BookmarksTab(key: ValueKey('bm$_bookmarksKey')),
            _FavoritesTab(key: ValueKey('fav$_favoritesKey')),
            _ProfileTab(onLogout: () => _showLogoutDialog(context)),
          ],
        ),
      ),
      bottomNavigationBar: CustomNavBar(
        selectedIndex: _selectedTab,
        onTap: (i) => setState(() {
          _selectedTab = i;
          if (i == 1) _bookmarksKey++;
          if (i == 2) _favoritesKey++;
        }),
      ),
    );
  }

  Widget _buildHomeTab(BuildContext context, double screenHeight) {
    return RefreshIndicator(
      color: appPrimary,
      onRefresh: _loadData,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverAppBar(
            backgroundColor: appBg,
            floating: true,
            title: Row(
              children: [
                Image.asset(
                  'lib/presentation/resources/images/Logo.png',
                  width: 32,
                  height: 32,
                ),
                const SizedBox(width: 8),
                const Text('CineRank', style: AppStyles.appName),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.search, color: Colors.white),
                onPressed: () => context.pushNamed('search-screen'),
              ),
            ],
          ),

          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_trending.isNotEmpty) ...[
                  _SectionHeader(
                    title: 'Tendencias',
                    onSeeAll: () {
                      context.pushNamed(
                        MovieListScreen.name,
                        extra: {
                          'title': 'Tendencias',
                          'endpoint': '/trending/movie/week',
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: screenHeight * 0.45,
                    child: _HeroCarousel(movies: _trending.take(5).toList()),
                  ),
                ],

                const SizedBox(height: 24),
                if (_genres.isNotEmpty) ...[
                  _SectionHeader(title: 'Categorías', onSeeAll: null),
                  const SizedBox(height: 12),
                  _CategoriesGrid(genres: _genres),
                  const SizedBox(height: 24),
                ],

                _SectionHeader(
                  title: 'Películas',
                  onSeeAll: () {
                    context.pushNamed(
                      MovieListScreen.name,
                      extra: {
                        'title': 'Películas',
                        'endpoint': '/movie/top_rated',
                      },
                    );
                  },
                ),
                const SizedBox(height: 12),
                _HorizontalMovieList(movies: _topRated.take(10).toList()),

                const SizedBox(height: 24),
                _SectionHeader(
                  title: 'Próximos estrenos',
                  onSeeAll: () {
                    context.pushNamed(
                      MovieListScreen.name,
                      extra: {
                        'title': 'Próximos estrenos',
                        'endpoint': '/movie/upcoming',
                      },
                    );
                  },
                ),
                const SizedBox(height: 12),
                _HorizontalMovieList(movies: _upcoming.take(10).toList()),

                const SizedBox(height: 24),
                _SectionHeader(
                  title: 'Populares',
                  onSeeAll: () {
                    context.pushNamed(
                      MovieListScreen.name,
                      extra: {
                        'title': 'Populares',
                        'endpoint': '/movie/popular',
                      },
                    );
                  },
                ),
                const SizedBox(height: 12),
                _HorizontalMovieList(movies: _popular.take(10).toList()),

                const SizedBox(height: 24),
                _SectionHeader(
                  title: 'Destacados',
                  onSeeAll: () {
                    context.pushNamed(
                      MovieListScreen.name,
                      extra: {
                        'title': 'Destacados',
                        'endpoint': '/movie/top_rated',
                      },
                    );
                  },
                ),
                const SizedBox(height: 12),
                _TopProfilesList(movies: _topRated.take(5).toList()),
                const SizedBox(height: 24),
                _SectionHeader(
                  title: 'Series',
                  onSeeAll: () {
                    context.pushNamed(
                      MovieListScreen.name,
                      extra: {'title': 'Series', 'endpoint': '/tv/popular'},
                    );
                  },
                ),
                const SizedBox(height: 12),
                _TopProfilesList(movies: _series.take(5).toList()),
                const SizedBox(height: 24),
                _SectionHeader(title: 'Comentarios', onSeeAll: _showAllReviews),
                const SizedBox(height: 12),
                _ReviewsList(items: _reviews.take(5).toList()),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ApiHttpException implements Exception {
  final int statusCode;
  final String endpoint;
  final String body;

  const _ApiHttpException(this.statusCode, this.endpoint, this.body);

  @override
  String toString() => 'HTTP $statusCode para $endpoint: $body';
}

class _BookmarksTab extends StatefulWidget {
  const _BookmarksTab({super.key});
  @override
  State<_BookmarksTab> createState() => _BookmarksTabState();
}

class _BookmarksTabState extends State<_BookmarksTab> {
  List _movies = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final user = await AuthService().getCurrentUser();
    if (user == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }
    final uid = int.tryParse(user['id'].toString()) ?? 0;
    if (uid == 0) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }
    final movies = await DatabaseService().getBookmarks(uid);
    if (mounted)
      setState(() {
        _movies = movies;
        _isLoading = false;
      });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading)
      return const Center(child: CircularProgressIndicator(color: appPrimary));
    if (_movies.isEmpty)
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bookmark_outline, color: appTextDim, size: 48),
            SizedBox(height: 12),
            Text(
              'No tienes películas guardadas',
              style: TextStyle(color: appTextMuted, fontSize: 14),
            ),
          ],
        ),
      );
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.6,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: _movies.length,
      itemBuilder: (_, i) {
        final m = _movies[i];
        final poster = m['poster_path'] != null
            ? '$_imageUrl${m['poster_path']}'
            : null;
        return GestureDetector(
          onTap: () => context.pushNamed('movie-detail', extra: m),
          child: Column(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: poster != null
                      ? Image.network(
                          poster,
                          fit: BoxFit.cover,
                          width: double.infinity,
                        )
                      : Container(color: appInputBg),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                m['title'] ?? '',
                style: AppStyles.smallMuted,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FavoritesTab extends StatefulWidget {
  const _FavoritesTab({super.key});
  @override
  State<_FavoritesTab> createState() => _FavoritesTabState();
}

class _FavoritesTabState extends State<_FavoritesTab> {
  List _movies = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final user = await AuthService().getCurrentUser();
    if (user == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }
    final uid = int.tryParse(user['id'].toString()) ?? 0;
    if (uid == 0) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }
    final movies = await DatabaseService().getFavorites(uid);
    if (mounted)
      setState(() {
        _movies = movies;
        _isLoading = false;
      });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading)
      return const Center(child: CircularProgressIndicator(color: appPrimary));
    if (_movies.isEmpty)
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.favorite_outline, color: appTextDim, size: 48),
            SizedBox(height: 12),
            Text(
              'No tienes favoritos aún',
              style: TextStyle(color: appTextMuted, fontSize: 14),
            ),
          ],
        ),
      );
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 0.6,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemCount: _movies.length,
      itemBuilder: (_, i) {
        final m = _movies[i];
        final poster = m['poster_path'] != null
            ? '$_imageUrl${m['poster_path']}'
            : null;
        return GestureDetector(
          onTap: () => context.pushNamed('movie-detail', extra: m),
          child: Column(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: poster != null
                      ? Image.network(
                          poster,
                          fit: BoxFit.cover,
                          width: double.infinity,
                        )
                      : Container(color: appInputBg),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                m['title'] ?? '',
                style: AppStyles.smallMuted,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ProfileTab extends StatefulWidget {
  final VoidCallback onLogout;
  const _ProfileTab({required this.onLogout});

  @override
  State<_ProfileTab> createState() => _ProfileTabState();
}

class _ProfileTabState extends State<_ProfileTab> {
  String _name = '';
  String _email = '';
  int _favCount = 0;
  int _bmCount = 0;
  int _reviewCount = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final user = await AuthService().getCurrentUser();
    if (user == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }
    final uid = int.tryParse(user['id'].toString()) ?? 0;
    final db = DatabaseService();
    final results = await Future.wait([
      db.getCount('favorites', uid),
      db.getCount('bookmarks', uid),
      db.getCount('reviews', uid),
    ]);
    if (mounted) {
      setState(() {
        _name = user['nombre'] ?? '';
        _email = user['email'] ?? '';
        _favCount = results[0];
        _bmCount = results[1];
        _reviewCount = results[2];
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: appPrimary));
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          const SizedBox(height: 32),
          CircleAvatar(
            radius: 48,
            backgroundColor: appPrimary,
            child: Text(
              _name.isNotEmpty ? _name[0].toUpperCase() : '?',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 36,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(_name, style: AppStyles.screenTitle.copyWith(fontSize: 22)),
          const SizedBox(height: 4),
          Text(_email, style: AppStyles.smallMuted.copyWith(fontSize: 13)),
          const SizedBox(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _StatColumn(count: _favCount, label: 'Favoritos', icon: Icons.favorite),
              _StatColumn(count: _bmCount, label: 'Guardados', icon: Icons.bookmark),
              _StatColumn(count: _reviewCount, label: 'Reseñas', icon: Icons.comment),
            ],
          ),
          const SizedBox(height: 32),
          _ProfileBtn(
            icon: Icons.lock_outline,
            label: 'Cambiar contraseña',
            onTap: () => context.go('/cambiar-contrasena'),
          ),
          const SizedBox(height: 12),
          _ProfileBtn(
            icon: Icons.logout,
            label: 'Cerrar sesión',
            onTap: widget.onLogout,
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _StatColumn extends StatelessWidget {
  final int count;
  final String label;
  final IconData icon;
  const _StatColumn({required this.count, required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: appPrimary, size: 24),
        const SizedBox(height: 6),
        Text(
          count.toString(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: AppStyles.smallMuted.copyWith(fontSize: 11)),
      ],
    );
  }
}

class _ProfileBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _ProfileBtn({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: appInputBg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(icon, color: appPrimary, size: 22),
              const SizedBox(width: 14),
              Expanded(
                child: Text(label, style: const TextStyle(color: Colors.white, fontSize: 15)),
              ),
              const Icon(Icons.chevron_right, color: appTextDim, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroCarousel extends StatefulWidget {
  final List movies;
  const _HeroCarousel({required this.movies});

  @override
  State<_HeroCarousel> createState() => _HeroCarouselState();
}

class _HeroCarouselState extends State<_HeroCarousel> {
  final _controller = PageController();
  int _current = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      final next = (_current + 1) % widget.movies.length;
      _controller.animateToPage(
        next,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: PageView.builder(
            controller: _controller,
            onPageChanged: (i) => setState(() => _current = i),
            itemCount: widget.movies.length,
            itemBuilder: (_, i) {
              final m = widget.movies[i];
              final poster = m['backdrop_path'] != null
                  ? '$_backdropUrl${m['backdrop_path']}'
                  : null;
              return GestureDetector(
                key: ValueKey('hero_${m['id']}'),
                onTap: () => context.pushNamed('movie-detail', extra: m),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    poster != null
                        ? Image.network(poster, fit: BoxFit.cover)
                        : Container(color: appInputBg),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            appBg.withValues(alpha: 0.9),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 20,
                      left: 20,
                      right: 20,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            m['title'] ?? '',
                            style: AppStyles.screenTitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(
                                Icons.star,
                                color: appPrimary,
                                size: 16,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                (m['vote_average'] ?? 0).toStringAsFixed(1),
                                style: AppStyles.link,
                              ),
                            ],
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
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            widget.movies.length,
            (i) => AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: i == _current ? 20 : 6,
              height: 6,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              decoration: BoxDecoration(
                color: i == _current ? appPrimary : appTextDim,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CategoriesGrid extends StatelessWidget {
  final List _genres;
  const _CategoriesGrid({required List genres}) : _genres = genres;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _genres.length,
        itemBuilder: (_, i) {
          final g = _genres[i];
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ActionChip(
              label: Text(
                g['name'] ?? '',
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
              backgroundColor: appInputBg,
              side: const BorderSide(color: appFieldBorder),
              onPressed: () {
                context.pushNamed(
                  CategoryMoviesScreen.name,
                  extra: {'genreId': g['id'], 'genreName': g['name']},
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _HorizontalMovieList extends StatelessWidget {
  final List movies;
  const _HorizontalMovieList({required this.movies});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200,
      child: ShaderMask(
        shaderCallback: (bounds) => LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Colors.white, Colors.white, Colors.transparent],
          stops: const [0.0, 0.75, 1.0],
        ).createShader(bounds),
        blendMode: BlendMode.dstIn,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          itemCount: movies.length,
          itemBuilder: (_, i) {
            final m = movies[i];
            final poster = m['poster_path'] != null
                ? '$_imageUrl${m['poster_path']}'
                : null;
            return GestureDetector(
              key: ValueKey('hlist_${m['id']}'),
              onTap: () => context.pushNamed('movie-detail', extra: m),
              child: Container(
                width: 120,
                margin: const EdgeInsets.only(right: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: poster != null
                          ? Image.network(
                              poster,
                              height: 150,
                              width: 120,
                              fit: BoxFit.cover,
                            )
                          : Container(height: 150, color: appInputBg),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      m['title'] ?? '',
                      style: AppStyles.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Row(
                      children: [
                        const Icon(Icons.star, color: appPrimary, size: 12),
                        const SizedBox(width: 2),
                        Text(
                          (m['vote_average'] ?? 0).toStringAsFixed(1),
                          style: AppStyles.smallMuted,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ReviewsList extends StatelessWidget {
  final List items;
  final bool scrollable;
  const _ReviewsList({required this.items, this.scrollable = false});

  void _showReviewDetails(BuildContext context, Map<String, dynamic> review) {
    final isReview = review['author'] != null;
    final title = isReview ? (review['movie_title'] ?? '') : (review['title'] ?? '');
    final posterPath = isReview ? review['movie_poster'] : review['poster_path'];
    final poster = posterPath != null ? '$_imageUrl$posterPath' : null;
    final rating = isReview
        ? ((review['author_details']?['rating'] ?? 0) / 2)
        : ((review['vote_average'] ?? 0) / 2);
    final subtitle = isReview ? (review['content'] ?? '') : (review['overview'] ?? '');
    final author = isReview ? (review['author'] ?? '') : null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: appBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.5,
        minChildSize: 0.35,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => SafeArea(
          child: SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: appTextDim,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: poster != null
                          ? Image.network(
                              poster,
                              width: 64,
                              height: 92,
                              fit: BoxFit.cover,
                            )
                          : Container(width: 64, height: 92, color: appBg),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: AppStyles.screenTitle.copyWith(fontSize: 18),
                          ),
                          if (author != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              author,
                              style: AppStyles.smallMuted,
                            ),
                          ],
                          const SizedBox(height: 6),
                          _ratingStars(rating),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  subtitle,
                  style: AppStyles.screenSubtitle.copyWith(fontSize: 13),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _ratingStars(double rating, {double size = 14}) {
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

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: !scrollable,
      physics: scrollable
          ? const AlwaysScrollableScrollPhysics()
          : const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: items.length,
      itemBuilder: (_, i) {
        final m = items[i];
        final isReview = m['author'] != null;
        final title = isReview ? (m['movie_title'] ?? '') : (m['title'] ?? '');
        final posterPath = isReview ? m['movie_poster'] : m['poster_path'];
        final poster = posterPath != null ? '$_imageUrl$posterPath' : null;
        final rating = isReview
            ? ((m['author_details']?['rating'] ?? 0) / 2)
            : ((m['vote_average'] ?? 0) / 2);
        final subtitle = isReview
            ? (m['content'] ?? '')
            : (m['overview'] ?? '');
        final author = isReview ? (m['author'] ?? '') : null;

        return GestureDetector(
          onTap: () => _showReviewDetails(context, Map<String, dynamic>.from(m as Map)),
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: appInputBg,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: poster != null
                      ? Image.network(
                          poster,
                          width: 50,
                          height: 70,
                          fit: BoxFit.cover,
                        )
                      : Container(width: 50, height: 70, color: appBg),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppStyles.screenSubtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (author != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          author,
                          style: AppStyles.smallMuted.copyWith(fontSize: 11),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 4),
                      _ratingStars(rating),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: AppStyles.smallMuted,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TopProfilesList extends StatelessWidget {
  final List movies;
  const _TopProfilesList({required this.movies});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 160,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: movies.length,
        itemBuilder: (_, i) {
          final m = movies[i];
          final poster = m['poster_path'] != null
              ? '$_imageUrl${m['poster_path']}'
              : null;
          return GestureDetector(
            key: ValueKey('top_${m['id']}'),
            onTap: () => context.pushNamed('movie-detail', extra: m),
            child: Container(
              width: 140,
              margin: const EdgeInsets.only(right: 12),
              decoration: BoxDecoration(
                color: appInputBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: poster != null
                        ? Image.network(poster, fit: BoxFit.cover)
                        : Container(color: appBg),
                  ),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          appBg.withValues(alpha: 0.9),
                        ],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 8,
                    left: 8,
                    right: 8,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          m['title'] ?? m['name'] ?? '',
                          style: AppStyles.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Row(
                          children: [
                            const Icon(Icons.star, color: appPrimary, size: 12),
                            const SizedBox(width: 2),
                            Text(
                              (m['vote_average'] ?? 0).toStringAsFixed(1),
                              style: AppStyles.smallMuted,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;
  const _SectionHeader({required this.title, this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: AppStyles.screenTitle.copyWith(fontSize: 18)),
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
      ),
    );
  }
}
