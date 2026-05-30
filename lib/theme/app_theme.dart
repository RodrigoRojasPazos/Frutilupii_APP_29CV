import 'dart:ffi';

import 'package:flutter/material.dart';
// es una clase que reprecenta toda la configuracion visual de la app
//gettheme es un metodo que devuelve un objeto de tipo ThemeData, que es la clase que contiene toda la configuracion visual de la app, como colores, tipografia, etc.

// Cramos una clase para agrupar la configuracion de nuestro tema
class AppTheme {
  ThemeData getheme() => ThemeData(
    //useMaterial3 es una propiedad de ThemeData que se utiliza para activar el uso de Material Design 3 en la app, lo que permite utilizar las nuevas caracteristicas y estilos de Material Design 3 en la app.
    useMaterial3: true,
    //colorScheme es una propiedad de ThemeData que se utiliza para definir los colores de la app, colorSchemeSeed es una propiedad que se utiliza para definir el color principal de la app, a partir del cual se generan los demas colores de la app.
    //primarios secundarios y acentos
    colorSchemeSeed: const Color(0xFF6750A4),
  );
}
