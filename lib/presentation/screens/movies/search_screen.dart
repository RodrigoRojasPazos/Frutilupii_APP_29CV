import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:frutilupii/presentation/resources/colors/color.dart';
import 'package:frutilupii/presentation/resources/styles/app_styles.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

final _apiKey = dotenv.env['THE_MOVIEDB_KEY'] ?? '';
const _baseUrl = 'https://api.themoviedb.org/3';
const _imageUrl = 'https://image.tmdb.org/t/p/w185';
const _lang = 'es-MX';

class SearchScreen extends StatefulWidget {
  static const name = 'search-screen';
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _queryController = TextEditingController();
  final _focusNode = FocusNode();
  List _results = [];
  bool _isLoading = false;
  bool _hasSearched = false;
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _focusNode.requestFocus();
    _queryController.addListener(_onQueryChanged);
  }

  @override
  void dispose() {
    _queryController.removeListener(_onQueryChanged);
    _queryController.dispose();
    _focusNode.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onQueryChanged() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      final q = _queryController.text.trim();
      if (q.isNotEmpty) {
        _search(q);
      } else {
        setState(() {
          _results = [];
          _hasSearched = false;
        });
      }
    });
  }

  Future<void> _search(String query) async {
    setState(() => _isLoading = true);
    try {
      final uri = Uri.parse(
        '$_baseUrl/search/movie?api_key=$_apiKey&language=$_lang&query=${Uri.encodeComponent(query)}',
      );
      final res = await http.get(uri);
      final data = jsonDecode(res.body);
      if (!mounted) return;

      final allResults = data['results'] ?? [];
      final normalizedQuery = _normalize(query);

      final filtered = allResults.where((m) {
        final title = _normalize(m['title'] ?? '');
        return title.contains(normalizedQuery);
      }).toList();

      setState(() {
        _results = filtered;
        _hasSearched = true;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasSearched = true;
      });
    }
  }

  Future<void> _refreshSearch() async {
    final q = _queryController.text.trim();
    if (q.isEmpty) return;
    await _search(q);
  }

  String _normalize(String text) {
    return text
        .toLowerCase()
        .trim()
        .replaceAll('á', 'a')
        .replaceAll('é', 'e')
        .replaceAll('í', 'i')
        .replaceAll('ó', 'o')
        .replaceAll('ú', 'u')
        .replaceAll('ñ', 'n');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBg,
      appBar: AppBar(
        backgroundColor: appBg,
        iconTheme: const IconThemeData(color: Colors.white),
        title: SizedBox(
          height: 40,
          child: TextField(
            controller: _queryController,
            focusNode: _focusNode,
            style: const TextStyle(color: Colors.white, fontSize: 14),
            decoration: InputDecoration(
              hintText: 'Buscar películas...',
              hintStyle: const TextStyle(color: appTextDim),
              prefixIcon: const Icon(Icons.search, color: appTextDim, size: 20),
              suffixIcon: _queryController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(
                        Icons.clear,
                        color: appTextDim,
                        size: 18,
                      ),
                      onPressed: () {
                        _queryController.clear();
                        setState(() {
                          _results = [];
                          _hasSearched = false;
                        });
                      },
                    )
                  : null,
              filled: true,
              fillColor: appInputBg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                vertical: 0,
                horizontal: 12,
              ),
            ),
          ),
        ),
      ),
      body: RefreshIndicator(
        color: appPrimary,
        onRefresh: _refreshSearch,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            if (_isLoading)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: CircularProgressIndicator(color: appPrimary),
                ),
              )
            else if (_hasSearched && _results.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.search_off, color: appTextDim, size: 48),
                      SizedBox(height: 12),
                      Text(
                        'No se encontraron resultados',
                        style: TextStyle(color: appTextMuted, fontSize: 16),
                      ),
                    ],
                  ),
                ),
              )
            else if (_results.isEmpty)
              const SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.movie_outlined, color: appTextDim, size: 48),
                      SizedBox(height: 12),
                      Text(
                        'Escribe al menos 1 caracter para buscar',
                        style: TextStyle(color: appTextMuted, fontSize: 14),
                      ),
                    ],
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 3,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.6,
                  ),
                  delegate: SliverChildBuilderDelegate((_, i) {
                    final m = _results[i];
                    final poster = m['poster_path'] != null
                        ? '$_imageUrl${m['poster_path']}'
                        : null;
                    return GestureDetector(
                      onTap: () => context.pushNamed('movie-detail', extra: m),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: poster != null
                                  ? Image.network(
                                      poster,
                                      fit: BoxFit.cover,
                                      width: double.infinity,
                                    )
                                  : Container(
                                      color: appInputBg,
                                      child: const Center(
                                        child: Icon(
                                          Icons.movie,
                                          color: appTextDim,
                                        ),
                                      ),
                                    ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              m['title'] ?? '',
                              style: AppStyles.smallMuted,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    );
                  }, childCount: _results.length),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
