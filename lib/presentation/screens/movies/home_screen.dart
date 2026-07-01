import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:frutilupii/presentation/resources/colors/color.dart';
import 'package:frutilupii/presentation/resources/styles/app_styles.dart';
import 'package:frutilupii/presentation/screens/movies/movie_list_screen.dart';
import 'package:frutilupii/presentation/screens/auth/login_screen.dart';
import 'package:frutilupii/presentation/widgets/custom_navbar.dart';
import 'package:frutilupii/services/auth_service.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

final _apiKey = dotenv.env['THE_MOVIEDB_KEY'] ?? '';
const _baseUrl  = 'https://api.themoviedb.org/3';
const _imageUrl = 'https://image.tmdb.org/t/p/w185';
const _backdropUrl = 'https://image.tmdb.org/t/p/w780';
const _lang     = 'es-MX';

class HomeScreen extends StatefulWidget {
  static const name = 'home_screen';
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List _trending  = [];
  List _topRated  = [];
  List _popular   = [];
  List _upcoming  = [];
  List _genres    = [];
  List _series    = [];
  bool _isLoading = true;
  int  _selectedTab = 0;

  final List _reviews = [
    {
      'author': 'PelículasFan_23',
      'author_details': {'rating': 8},
      'content': 'Una experiencia visual increíble. La fotografía y la banda sonora te atrapan desde el primer minuto. El mejor estreno del año sin duda.',
      'movie_title': 'Mortal Kombat II',
      'movie_poster': '/niXSl8jLAZu9fL1ywfNyLGCRXLh.jpg',
    },
    {
      'author': 'CineAdicto_89',
      'author_details': {'rating': 9},
      'content': 'Me sorprendió gratamente. La historia tiene giros inesperados y las actuaciones son de primer nivel. La recomiendo totalmente.',
      'movie_title': 'Toy Story 5',
      'movie_poster': '/zkQmhKTszD48vEcjIfwAlqLnGSr.jpg',
    },
    {
      'author': 'LaButacaCrítica',
      'author_details': {'rating': 7},
      'content': 'Buena película de acción con efectos especiales espectaculares. La trama es sencilla pero cumple su propósito de entretener.',
      'movie_title': 'The Furious',
      'movie_poster': '/ryOVzYoGhiOn4QtkwSa8pUTivPO.jpg',
    },
    {
      'author': 'MaratónDePelículas',
      'author_details': {'rating': 10},
      'content': 'Obra maestra. Cada escena está cuidada al detalle. La narrativa es profunda y emotiva. Definitivamente la veré varias veces más.',
      'movie_title': 'Super Mario Galaxy: La película',
      'movie_poster': '/4Js0gYWxuvTN6b8iAaSF1cSQzBs.jpg',
    },
    {
      'author': 'NocheDeCine',
      'author_details': {'rating': 6},
      'content': 'Entretenida pero predecible. Los efectos están bien logrados pero la historia no aporta nada nuevo al género. Perfecta para ver sin pensar.',
      'movie_title': 'El día de la revelación',
      'movie_poster': '/pigU63pWFuXkq2MBc865GpFG4UP.jpg',
    },
    {
      'author': 'Cinéfilo_987',
      'author_details': {'rating': 8},
      'content': 'La dirección es impecable y el guión está muy bien estructurado. Los actores logran transmitir emociones genuinas. Una joya del cine actual.',
      'movie_title': 'Obsesión',
      'movie_poster': '/rmCkNtzYR2xTOO3ZXmIqB5zgYdE.jpg',
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final results = await Future.wait([
        _fetch('/trending/movie/week'),
        _fetch('/movie/top_rated'),
        _fetch('/movie/popular'),
        _fetch('/movie/upcoming'),
        _fetch('/genre/movie/list'),
        _fetch('/tv/popular'),
      ]);

      setState(() {
        _trending  = results[0]['results'] ?? [];
        _topRated  = results[1]['results'] ?? [];
        _popular   = results[2]['results'] ?? [];
        _upcoming  = results[3]['results'] ?? [];
        _genres    = results[4]['genres'] ?? [];
        _series    = results[5]['results'] ?? [];
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Error en _loadData: $e');
      setState(() => _isLoading = false);
    }
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: appInputBg,
        title: const Text('Cerrar sesión', style: TextStyle(color: Colors.white)),
        content: const Text('¿Estás seguro de que quieres cerrar sesión?',
            style: TextStyle(color: appTextMuted)),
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
            child: const Text('Cerrar sesión', style: TextStyle(color: appPrimary)),
          ),
        ],
      ),
    );
  }

  Future<Map> _fetch(String endpoint) async {
    final uri = Uri.parse('$_baseUrl$endpoint?api_key=$_apiKey&language=$_lang');
    final res = await http.get(uri);
    if (res.statusCode != 200) {
      debugPrint('HTTP ${res.statusCode} para $endpoint: ${res.body}');
    }
    return jsonDecode(res.body);
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: appBg,
      body: SafeArea(
        child: IndexedStack(
          index: _selectedTab,
          children: [
            _isLoading
                ? const Center(child: CircularProgressIndicator(color: appPrimary))
                : _buildHomeTab(context, screenHeight),
            const _PlaceholderTab(icon: Icons.bookmark_outline, message: 'Próximamente'),
            const _PlaceholderTab(icon: Icons.favorite_outline, message: 'Próximamente'),
            _ProfileTab(onLogout: () => _showLogoutDialog(context)),
          ],
        ),
      ),
      bottomNavigationBar: CustomNavBar(
        selectedIndex: _selectedTab,
        onTap: (i) => setState(() => _selectedTab = i),
      ),
    );
  }

  Widget _buildHomeTab(BuildContext context, double screenHeight) {
    return CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: appBg,
            floating: true,
            title: Row(
              children: [
                Image.asset('lib/presentation/resources/images/Logo.png', width: 32, height: 32),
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
                  _SectionHeader(title: 'Tendencias', onSeeAll: () {
                    context.pushNamed(MovieListScreen.name, extra: {'title': 'Tendencias', 'endpoint': '/trending/movie/week'});
                  }),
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

                _SectionHeader(title: 'Películas', onSeeAll: () {
                  context.pushNamed(MovieListScreen.name, extra: {'title': 'Películas', 'endpoint': '/movie/top_rated'});
                }),
                const SizedBox(height: 12),
                _HorizontalMovieList(movies: _topRated.take(10).toList()),

                const SizedBox(height: 24),
                _SectionHeader(title: 'Próximos estrenos', onSeeAll: () {
                  context.pushNamed(MovieListScreen.name, extra: {'title': 'Próximos estrenos', 'endpoint': '/movie/upcoming'});
                }),
                const SizedBox(height: 12),
                _HorizontalMovieList(movies: _upcoming.take(10).toList()),

                const SizedBox(height: 24),
                _SectionHeader(title: 'Populares', onSeeAll: () {
                  context.pushNamed(MovieListScreen.name, extra: {'title': 'Populares', 'endpoint': '/movie/popular'});
                }),
                const SizedBox(height: 12),
                _HorizontalMovieList(movies: _popular.take(10).toList()),

                const SizedBox(height: 24),
                _SectionHeader(title: 'Destacados', onSeeAll: () {
                  context.pushNamed(MovieListScreen.name, extra: {'title': 'Destacados', 'endpoint': '/movie/top_rated'});
                }),
                const SizedBox(height: 12),
                _TopProfilesList(movies: _topRated.take(5).toList()),
                const SizedBox(height: 24),
                _SectionHeader(title: 'Series', onSeeAll: () {
                  context.pushNamed(MovieListScreen.name, extra: {'title': 'Series', 'endpoint': '/tv/popular'});
                }),
                const SizedBox(height: 12),
                _TopProfilesList(movies: _series.take(5).toList()),
                const SizedBox(height: 24),
                _SectionHeader(title: 'Comentarios', onSeeAll: () {}),
                const SizedBox(height: 12),
                _ReviewsList(items: _reviews.take(5).toList()),
              ],
            ),
          ),
        ],
    );
  }
}

class _PlaceholderTab extends StatelessWidget {
  final IconData icon;
  final String message;
  const _PlaceholderTab({required this.icon, required this.message});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: appTextDim, size: 48),
          const SizedBox(height: 12),
          Text(message, style: const TextStyle(color: appTextMuted, fontSize: 14)),
        ],
      ),
    );
  }
}

class _ProfileTab extends StatelessWidget {
  final VoidCallback onLogout;
  const _ProfileTab({required this.onLogout});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ElevatedButton.icon(
        onPressed: onLogout,
        icon: const Icon(Icons.logout),
        label: const Text('Cerrar sesión'),
        style: ElevatedButton.styleFrom(
          backgroundColor: appInputBg,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
      _controller.animateToPage(next, duration: const Duration(milliseconds: 600), curve: Curves.easeInOut);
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
                          colors: [Colors.transparent, appBg.withValues(alpha: 0.9)],
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 20, left: 20, right: 20,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(m['title'] ?? '', style: AppStyles.screenTitle,
                              maxLines: 2, overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 6),
                          Row(children: [
                            const Icon(Icons.star, color: appPrimary, size: 16),
                            const SizedBox(width: 4),
                            Text((m['vote_average'] ?? 0).toStringAsFixed(1), style: AppStyles.link),
                          ]),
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
          children: List.generate(widget.movies.length, (i) => AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            width: i == _current ? 20 : 6,
            height: 6,
            margin: const EdgeInsets.symmetric(horizontal: 3),
            decoration: BoxDecoration(
              color: i == _current ? appPrimary : appTextDim,
              borderRadius: BorderRadius.circular(3),
            ),
          )),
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
              label: Text(g['name'] ?? '', style: const TextStyle(color: Colors.white, fontSize: 13)),
              backgroundColor: appInputBg,
              side: const BorderSide(color: appFieldBorder),
              onPressed: () {
                context.pushNamed(CategoryMoviesScreen.name, extra: {
                  'genreId': g['id'],
                  'genreName': g['name'],
                });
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
          final poster = m['poster_path'] != null ? '$_imageUrl${m['poster_path']}' : null;
          return Container(
            width: 120,
            margin: const EdgeInsets.only(right: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: poster != null
                      ? Image.network(poster, height: 150, width: 120, fit: BoxFit.cover)
                      : Container(height: 150, color: appInputBg),
                ),
                const SizedBox(height: 4),
                Text(m['title'] ?? '', style: AppStyles.label,
                    maxLines: 1, overflow: TextOverflow.ellipsis),
                Row(children: [
                  const Icon(Icons.star, color: appPrimary, size: 12),
                  const SizedBox(width: 2),
                  Text((m['vote_average'] ?? 0).toStringAsFixed(1), style: AppStyles.smallMuted),
                ]),
              ],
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
  const _ReviewsList({required this.items});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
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
        final subtitle = isReview ? (m['content'] ?? '') : (m['overview'] ?? '');
        final author = isReview ? (m['author'] ?? '') : null;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: appInputBg, borderRadius: BorderRadius.circular(12)),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: poster != null
                    ? Image.network(poster, width: 50, height: 70, fit: BoxFit.cover)
                    : Container(width: 50, height: 70, color: appBg),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppStyles.screenSubtitle,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    if (author != null) ...[
                      const SizedBox(height: 2),
                      Text(author, style: AppStyles.smallMuted.copyWith(fontSize: 11),
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                    const SizedBox(height: 4),
                    Row(
                      children: List.generate(5, (s) => Icon(
                        Icons.star, size: 14,
                        color: s < rating.round() ? appPrimary : appTextDim,
                      )),
                    ),
                    const SizedBox(height: 4),
                    Text(subtitle, style: AppStyles.smallMuted,
                        maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ),
              ),
            ],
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
          final poster = m['poster_path'] != null ? '$_imageUrl${m['poster_path']}' : null;
          return Container(
            width: 140,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(color: appInputBg, borderRadius: BorderRadius.circular(12)),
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
                      colors: [Colors.transparent, appBg.withValues(alpha: 0.9)],
                    ),
                  ),
                ),
                Positioned(
                  bottom: 8, left: 8, right: 8,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(m['title'] ?? m['name'] ?? '', style: AppStyles.label,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      Row(children: [
                        const Icon(Icons.star, color: appPrimary, size: 12),
                        const SizedBox(width: 2),
                        Text((m['vote_average'] ?? 0).toStringAsFixed(1), style: AppStyles.smallMuted),
                      ]),
                    ],
                  ),
                ),
              ],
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