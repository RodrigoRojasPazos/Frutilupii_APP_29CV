import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:frutilupii/presentation/resources/colors/color.dart';
import 'package:frutilupii/presentation/resources/styles/app_styles.dart';
import 'package:frutilupii/presentation/widgets/custom_navbar.dart';

class FavoritesScreen extends StatelessWidget {
  static const name = 'favorites_screen';
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBg,
      appBar: AppBar(
        backgroundColor: appBg,
        title: const Text('CineRank', style: AppStyles.appName),
      ),
      body: const Center(
        child: Text('Favoritos', style: AppStyles.screenTitle),
      ),
      bottomNavigationBar: CustomNavBar(
        selectedIndex: 2,
        onItemTapped: (index) {
          switch (index) {
            case 0:
              context.goNamed('home_screen');
            case 1:
              context.goNamed('bookmarks_screen');
            case 3:
              context.goNamed('profile_screen');
          }
        },
      ),
    );
  }
}
