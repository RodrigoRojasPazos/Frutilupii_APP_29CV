import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:frutilupii/presentation/resources/colors/color.dart';
import 'package:frutilupii/presentation/resources/styles/app_styles.dart';

final _apiKey = dotenv.env['THE_MOVIEDB_KEY'] ?? '';
const _baseUrl  = 'https://api.themoviedb.org/3';
const _imageUrl = 'https://image.tmdb.org/t/p/w300';
const _backdropUrl = 'https://image.tmdb.org/t/p/w780';
const _lang     = 'es-MX';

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
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDetails();
  }

  Future<void> _loadDetails() async {
    try {
      final id = widget.movie['id'];
      final results = await Future.wait([
        _fetch('/movie/$id'),
        _fetch('/movie/$id/credits'),
      ]);
      setState(() {
        _details = results[0];
        _credits = (results[1]['cast'] as List?)?.take(10).toList() ?? [];
        _isLoading = false;
      });
    } catch (_) {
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
    final m = _details ?? widget.movie;
    final backdrop = m['backdrop_path'] != null ? '$_backdropUrl${m['backdrop_path']}' : null;
    final poster = m['poster_path'] != null ? '$_imageUrl${m['poster_path']}' : null;
    final genres = (m['genres'] as List?)?.map((g) => g['name'] as String).toList() ?? [];

    return Scaffold(
      backgroundColor: appBg,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: appPrimary))
          : CustomScrollView(
              slivers: [
                SliverAppBar(
                  backgroundColor: appBg,
                  expandedHeight: 280,
                  pinned: true,
                  iconTheme: IconThemeData(color: appPrimary),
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
                                  ? Image.network(poster, width: 120, height: 180, fit: BoxFit.cover)
                                  : Container(width: 120, height: 180, color: appInputBg),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(m['title'] ?? '', style: AppStyles.screenTitle.copyWith(fontSize: 20)),
                                  const SizedBox(height: 8),
                                  Row(children: [
                                    const Icon(Icons.star, color: appPrimary, size: 18),
                                    const SizedBox(width: 4),
                                    Text((m['vote_average'] ?? 0).toStringAsFixed(1), style: AppStyles.link.copyWith(fontSize: 16)),
                                    const SizedBox(width: 12),
                                    Text(m['release_date']?.toString().substring(0, 4) ?? '', style: AppStyles.mutedText),
                                  ]),
                                  const SizedBox(height: 8),
                                  if (genres.isNotEmpty)
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 4,
                                      children: genres.map((g) => Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                        decoration: BoxDecoration(
                                          color: appInputBg,
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(color: appFieldBorder),
                                        ),
                                        child: Text(g, style: const TextStyle(color: appTextMuted, fontSize: 11)),
                                      )).toList(),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        Text(m['overview'] ?? '', style: AppStyles.screenSubtitle.copyWith(fontSize: 13)),
                        const SizedBox(height: 24),
                        if (_credits.isNotEmpty) ...[
                          Text('Reparto', style: AppStyles.screenTitle.copyWith(fontSize: 18)),
                          const SizedBox(height: 12),
                          SizedBox(
                            height: 100,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: _credits.length,
                              separatorBuilder: (_, _) => const SizedBox(width: 12),
                              itemBuilder: (_, i) {
                                final c = _credits[i];
                                final photo = c['profile_path'] != null ? '$_imageUrl${c['profile_path']}' : null;
                                return SizedBox(
                                  width: 70,
                                  child: Column(
                                    children: [
                                      CircleAvatar(
                                        radius: 30,
                                        backgroundImage: photo != null ? NetworkImage(photo) : null,
                                        backgroundColor: appInputBg,
                                        child: photo == null ? const Icon(Icons.person, color: appTextDim) : null,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(c['name'] ?? '', style: AppStyles.smallMuted, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
