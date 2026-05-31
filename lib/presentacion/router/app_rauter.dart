//importamos go router para manejrar las rutas de la aplicación

import 'package:go_router/go_router.dart';
import '../screens/movies/home_screen.dart';
import '../screens/auth/login_screen.dart';

//Usar go router para manejar las rutas de la aplicación, es una librería que nos permite manejar las rutas de manera sencilla y eficiente, además de que nos permite manejar las rutas de manera declarativa, es decir, podemos definir las rutas de manera clara y concisa, lo que facilita el mantenimiento y la escalabilidad de la aplicación.
//creamos la configuracion global para definir la navegacion entre pantallas

final appRouter = GoRouter(
  initialLocation: '/login',

  routes: [
    GoRoute(
      //url de la ruta
      path: '/login',
      //nombre de la ruta
      name: LoginScreen.name,

      ///widget que se va a mostrar cuando se navegue a esta ruta
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      //url de la ruta
      path: '/',
      //nombre de la ruta
      name: HomeScreen.name,

      ///widget que se va a mostrar cuando se navegue a esta ruta
      builder: (context, state) => const HomeScreen(),
    ),
  ],
);
//este es el nombre de