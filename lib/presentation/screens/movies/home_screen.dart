// impm fltter widget
//stls
//definimos un widget de tipo stateless widget
//stateless widget es un widget que no tiene estado, es decir, no cambia su apariencia ni su comportamiento en función de la interacción del usuario o de los datos que recibe. Es un widget que se construye una sola vez y se mantiene igual durante toda su vida útil.
import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  //constante global dentro de la clase
  static const name =
      'home_screen'; // nombre de la ruta para navegar a esta pantalla

  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Placeholder());
  }
}
