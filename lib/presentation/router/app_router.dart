//importamos go router para manejrar las rutas de la aplicación

import 'package:go_router/go_router.dart';
import '../screens/movies/home_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';

//Usar go router para manejar las rutas de la aplicación, es una librería que nos permite manejar las rutas de manera sencilla y eficiente, además de que nos permite manejar las rutas de manera declarativa, es decir, podemos definir las rutas de manera clara y concisa, lo que facilita el mantenimiento y la escalabilidad de la aplicación.
//creamos la configuracion global para definir la navegacion entre pantallas

final appRouter = GoRouter(
  initialLocation: '/login',

  routes: [
    GoRoute(
      path: '/login',
      name: LoginScreen.name,
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/register',
      name: RegisterScreen.name,
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/',
      name: HomeScreen.name,
      builder: (context, state) => const HomeScreen(),
    ),
  ],
);