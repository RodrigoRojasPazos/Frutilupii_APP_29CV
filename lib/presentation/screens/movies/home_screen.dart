import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:frutilupii/presentation/resources/colors/color.dart';
import 'package:frutilupii/presentation/resources/styles/app_styles.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

// ── Constantes TMDB ───────────────────────────────────────
final _apiKey = dotenv.env['THE_MOVIEDB_KEY'] ?? '';
const _baseUrl  = 'https://api.themoviedb.org/3';
const _imageUrl = 'https://image.tmdb.org/t/p/w500';
const _lang     = 'es-MX';
// ──────────────────────────────────────────────────────────

class HomeScreen extends StatefulWidget {
  static const name = 'home_screen';
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List _trending  = [];
  List _topRated  = [];
  List _reviews   = [];
  bool _isLoading = true;
  int  _heroIndex = 0;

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
      ]);
      setState(() {
        _trending  = results[0]['results'] ?? [];
        _topRated  = results[1]['results'] ?? [];
        _reviews   = results[2]['results'] ?? [];
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
    }
  }

  Future<Map> _fetch(String endpoint) async {
    final uri = Uri.parse('$_baseUrl$endpoint?api_key=$_apiKey&language=$_lang');
    final res = await http.get(uri);
    return jsonDecode(res.body);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBg,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: appPrimary))
          : SafeArea(
              child: CustomScrollView(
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
                      IconButton(icon: const Icon(Icons.search, color: Colors.white), onPressed: () {}),
                      IconButton(icon: const Icon(Icons.person_outline, color: Colors.white), onPressed: () {}),
                    ],
                  ),

                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        if (_trending.isNotEmpty)
                          _HeroCarousel(movies: _trending.take(5).toList()),

                        const SizedBox(height: 24),
                        _SectionHeader(title: 'Películas', onSeeAll: () {}),
                        const SizedBox(height: 12),
                        _HorizontalMovieList(movies: _topRated.take(10).toList()),

                        const SizedBox(height: 24),
                        _SectionHeader(title: 'Reseñas recientes', onSeeAll: () {}),
                        const SizedBox(height: 12),
                        _ReviewsList(movies: _reviews.take(5).toList()),

                        const SizedBox(height: 24),
                        _SectionHeader(title: 'Destacados', onSeeAll: () {}),
                        const SizedBox(height: 12),
                        _TopProfilesList(movies: _topRated.skip(5).take(5).toList()),

                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
                ],
              ),
            ),

      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: appInputBg,
          border: Border(top: BorderSide(color: appBg.withValues(alpha: 0.9))),
        ),
        child: BottomNavigationBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          selectedItemColor: appPrimary,
          unselectedItemColor: appTextDim,
          type: BottomNavigationBarType.fixed,
          items: const [
            BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Inicio'),
            BottomNavigationBarItem(icon: Icon(Icons.bookmark_outline), label: 'Guardados'),
            BottomNavigationBarItem(icon: Icon(Icons.favorite_outline), label: 'Favoritos'),
          ],
        ),
      ),
    );
  }
}

// ── Hero Carrusel con autoplay ────────────────────────────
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
        SizedBox(
          height: 420,
          child: PageView.builder(
            controller: _controller,
            onPageChanged: (i) => setState(() => _current = i),
            itemCount: widget.movies.length,
            itemBuilder: (_, i) {
              final m = widget.movies[i];
              final poster = m['backdrop_path'] != null
                  ? '$_imageUrl${m['backdrop_path']}'
                  : null;
              return Stack(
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

// ── Lista horizontal de películas ─────────────────────────
class _HorizontalMovieList extends StatelessWidget {
  final List movies;
  const _HorizontalMovieList({required this.movies});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 200,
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
    );
  }
}

// ── Lista de reseñas ──────────────────────────────────────
class _ReviewsList extends StatelessWidget {
  final List movies;
  const _ReviewsList({required this.movies});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: movies.length,
      itemBuilder: (_, i) {
        final m = movies[i];
        final poster = m['poster_path'] != null ? '$_imageUrl${m['poster_path']}' : null;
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
                    Text(m['title'] ?? '', style: AppStyles.screenSubtitle,
                        maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Row(
                      children: List.generate(5, (s) => Icon(
                        Icons.star, size: 14,
                        color: s < ((m['vote_average'] ?? 0) / 2).round()
                            ? appPrimary : appTextDim,
                      )),
                    ),
                    const SizedBox(height: 4),
                    Text(m['overview'] ?? '', style: AppStyles.smallMuted,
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

// ── Top destacados ────────────────────────────────────────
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
                      Text(m['title'] ?? '', style: AppStyles.label,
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

// ── Header de sección ─────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onSeeAll;
  const _SectionHeader({required this.title, required this.onSeeAll});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: AppStyles.screenTitle.copyWith(fontSize: 18)),
          GestureDetector(onTap: onSeeAll, child: const Text('ver todo →', style: AppStyles.link)),
        ],
      ),
    );
  }
}
