import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../screens/movies/home_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/splash_screen.dart';
import '../screens/terms_screen.dart';


// Transición slide desde la derecha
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
      path: '/',
      name: HomeScreen.name,
      pageBuilder: (context, state) => CustomTransitionPage(
        key: state.pageKey,
        child: const HomeScreen(),
        transitionsBuilder: (context, animation, _, child) =>
            _slideTransition(animation, child),
      ),
    ),
  ],
);
