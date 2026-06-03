import 'package:flutter/material.dart';
import 'presentation/router/app_router.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    //.roter es una navegacion mas moderna, hacciendo en automatico la navegacion
    return MaterialApp.router(
      routerConfig: appRouter,
      debugShowCheckedModeBanner: false,
      theme: AppTheme().getheme(),
    );
  }
}
