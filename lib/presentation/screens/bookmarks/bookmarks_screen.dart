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

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final user = await AuthService().getCurrentUser();
    if (user == null) {
      setState(() => _isLoading = false);
      return;
    }
    final uid = int.tryParse(user['id'].toString()) ?? 0;
    if (uid == 0) {
      setState(() => _isLoading = false);
      return;
    }
    final db = DatabaseService();
    final movies = await db.getBookmarks(uid);
    if (mounted) setState(() { _movies = movies; _isLoading = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBg,
      appBar: AppBar(
        backgroundColor: appBg,
        title: const Text('CineRank', style: AppStyles.appName),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: appPrimary))
          : _movies.isEmpty
              ? const Center(child: Text('No tienes películas guardadas', style: AppStyles.screenSubtitle))
              : GridView.builder(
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
                    final poster = m['poster_path'] != null ? '$_imageUrl${m['poster_path']}' : null;
                    return GestureDetector(
                      onTap: () => context.pushNamed('movie-detail', extra: m),
                      child: Column(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: poster != null
                                  ? Image.network(poster, fit: BoxFit.cover, width: double.infinity)
                                  : Container(color: appInputBg),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(m['title'] ?? '', style: AppStyles.smallMuted, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
                        ],
                      ),
                    );
                  },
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
