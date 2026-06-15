import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'presentation/router/app_router.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  //prueba de funcionalidad API
  WidgetsFlutterBinding.ensureInitialized();

  await dotenv.load(fileName: ".env");

  print(dotenv.env['THE_MOVIEDB_KEY']); // Prueba temporal

  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
      theme: AppTheme().getheme(),
    );
  }
}