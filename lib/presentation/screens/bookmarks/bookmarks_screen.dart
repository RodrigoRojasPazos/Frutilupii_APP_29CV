import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:frutilupii/presentation/resources/colors/color.dart';
import 'package:frutilupii/presentation/resources/styles/app_styles.dart';
import 'package:frutilupii/presentation/widgets/custom_navbar.dart';
import 'package:frutilupii/services/database_service.dart';
import 'package:frutilupii/services/auth_service.dart';

const _imageUrl = 'https://image.tmdb.org/t/p/w300';

class BookmarksScreen extends StatefulWidget {
  static const name = 'bookmarks_screen';
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  List _movies = [];
  bool _isLoading = true;
  bool _isRefreshing = false;
  bool _refreshRequested = false;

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
    final db = DatabaseService();
    final movies = await db.getBookmarks(uid);
    if (mounted)
      setState(() {
        _movies = movies;
        _isLoading = false;
      });
  }

  Future<void> _refreshFromPull() async {
    if (_isRefreshing) return;
    if (mounted) setState(() => _isRefreshing = true);
    try {
      await _load();
    } finally {
      if (mounted) setState(() => _isRefreshing = false);
    }
  }

  bool _handleScrollNotification(ScrollNotification notification) {
    if (_isRefreshing || _refreshRequested) return false;
    if (notification.metrics.pixels > notification.metrics.minScrollExtent) {
      return false;
    }

    if (notification is ScrollUpdateNotification &&
        notification.scrollDelta != null &&
        notification.scrollDelta! < 0 &&
        notification.dragDetails != null) {
      _refreshRequested = true;
      _refreshFromPull().whenComplete(() {
        _refreshRequested = false;
      });
    }

    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBg,
      appBar: AppBar(
        backgroundColor: appBg,
        title: const Text('CineRank', style: AppStyles.appName),
        actions: [
          IconButton(
            onPressed: _isRefreshing ? null : _refreshFromPull,
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Recargar guardados',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: appPrimary))
          : NotificationListener<ScrollNotification>(
              onNotification: _handleScrollNotification,
              child: Stack(
                children: [
                  ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      const SizedBox(height: 16),
                      if (_movies.isEmpty)
                        const SizedBox(
                          height: 420,
                          child: Center(
                            child: Text(
                              'No tienes películas guardadas',
                              style: AppStyles.screenSubtitle,
                            ),
                          ),
                        )
                      else
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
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
                                onTap: () =>
                                    context.pushNamed('movie-detail', extra: m),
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
                          ),
                        ),
                    ],
                  ),
                  if (_isRefreshing)
                    const Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: LinearProgressIndicator(minHeight: 2),
                    ),
                ],
              ),
            ),
      bottomNavigationBar: CustomNavBar(
        selectedIndex: 1,
        onTap: (index) {
          switch (index) {
            case 0:
              context.goNamed('home_screen');
            case 2:
              context.goNamed('favorites_screen');
            case 3:
              context.goNamed('profile_screen');
          }
        },
      ),
    );
  }
}
