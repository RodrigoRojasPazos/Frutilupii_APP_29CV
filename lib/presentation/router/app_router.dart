import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/movies/home_screen.dart';
import '../screens/movies/movie_list_screen.dart';
import '../screens/movies/search_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/auth/terms_screen.dart';
import '../screens/splash_screen.dart';
import '../screens/movies/movie_detail_screen.dart';
import '../screens/bookmarks/bookmarks_screen.dart';
import '../screens/favorites/favorites_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/auth/cambiar_contrasena_screen.dart';
import '../widgets/offline_state_view.dart';

Widget _slideTransition(Animation<double> animation, Widget child) {
  return SlideTransition(
    position: Tween<Offset>(
      begin: const Offset(1.0, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: animation, curve: Curves.easeInOut)),
    child: child,
  );
}

final appRouter = GoRouter(
initialLocation: '/splash',

  errorBuilder: (context, state) => OfflineStateView(
    statusCode: 404,
    title: 'Página no encontrada',
    message: 'La ruta "${state.uri}" no existe. Revisa la URL e inténtalo de nuevo.',
    onRetry: () => context.go('/'),
    onSavedReviews: () => context.go('/bookmarks'),
  ),

  routes: [
    GoRoute(
      path: '/splash',
      name: SplashScreen.name,
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const SplashScreen(),
        transitionsBuilder: (context, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    ),
    GoRoute(
      path: '/login',
      name: LoginScreen.name,
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const LoginScreen(),
        transitionsBuilder: (context, animation, _, child) =>
            _slideTransition(animation, child),
      ),
    ),
    GoRoute(
      path: '/register',
      name: RegisterScreen.name,
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const RegisterScreen(),
        transitionsBuilder: (context, animation, _, child) =>
            _slideTransition(animation, child),
      ),
    ),
    GoRoute(
      path: '/',
      name: HomeScreen.name,
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const HomeScreen(),
        transitionsBuilder: (context, animation, _, child) =>
            _slideTransition(animation, child),
      ),
    ),
    GoRoute(
      path: '/movies',
      name: MovieListScreen.name,
      pageBuilder: (context, state) {
        final extra = state.extra as Map;
        return CustomTransitionPage(
          key: state.pageKey,
          child: MovieListScreen(title: extra['title'], endpoint: extra['endpoint']),
          transitionsBuilder: (context, animation, _, child) =>
              _slideTransition(animation, child),
        );
      },
    ),
    GoRoute(
      path: '/movie-detail',
      name: MovieDetailScreen.name,
      pageBuilder: (context, state) {
        final movie = state.extra as Map;
        return CustomTransitionPage(
          key: state.pageKey,
          child: MovieDetailScreen(movie: movie),
          transitionsBuilder: (context, animation, _, child) =>
              _slideTransition(animation, child),
        );
      },
    ),
    GoRoute(
      path: '/category-movies',
      name: CategoryMoviesScreen.name,
      pageBuilder: (context, state) {
        final extra = state.extra as Map;
        return CustomTransitionPage(
          key: state.pageKey,
          child: CategoryMoviesScreen(genreId: extra['genreId'], genreName: extra['genreName']),
          transitionsBuilder: (context, animation, _, child) =>
              _slideTransition(animation, child),
        );
      },
    ),
    GoRoute(
      path: '/terms',
      name: TermsScreen.name,
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const TermsScreen(),
        transitionsBuilder: (context, animation, _, child) =>
            _slideTransition(animation, child),
      ),
    ),
    GoRoute(
      path: '/search',
      name: SearchScreen.name,
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const SearchScreen(),
        transitionsBuilder: (context, animation, _, child) =>
            _slideTransition(animation, child),
      ),
    ),
    GoRoute(
      path: '/bookmarks',
      name: BookmarksScreen.name,
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const BookmarksScreen(),
        transitionsBuilder: (context, animation, _, child) =>
            _slideTransition(animation, child),
      ),
    ),
    GoRoute(
      path: '/favorites',
      name: FavoritesScreen.name,
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const FavoritesScreen(),
        transitionsBuilder: (context, animation, _, child) =>
            _slideTransition(animation, child),
      ),
    ),
    GoRoute(
      path: '/profile',
      name: ProfileScreen.name,
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const ProfileScreen(),
        transitionsBuilder: (context, animation, _, child) =>
            _slideTransition(animation, child),
      ),
    ),
    GoRoute(
      path: '/cambiar-contrasena',
      name: CambiarContrasenaScreen.name,
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const CambiarContrasenaScreen(),
        transitionsBuilder: (context, animation, _, child) =>
            _slideTransition(animation, child),
      ),
    ),
  ],
);
