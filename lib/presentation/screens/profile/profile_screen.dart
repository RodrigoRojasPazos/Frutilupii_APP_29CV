import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:frutilupii/presentation/resources/colors/color.dart';
import 'package:frutilupii/presentation/resources/styles/app_styles.dart';
import 'package:frutilupii/presentation/widgets/custom_navbar.dart';
import 'package:frutilupii/services/auth_service.dart';
import 'package:frutilupii/services/database_service.dart';

class ProfileScreen extends StatefulWidget {
  static const name = 'profile_screen';
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _name = '';
  String _email = '';
  int _favCount = 0;
  int _bmCount = 0;
  int _reviewCount = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final user = await AuthService().getCurrentUser();
    if (user == null) {
      if (mounted) setState(() => _isLoading = false);
      return;
    }
    final uid = int.tryParse(user['id'].toString()) ?? 0;
    final db = DatabaseService();
    final results = await Future.wait([
      db.getCount('favorites', uid),
      db.getCount('bookmarks', uid),
      db.getCount('reviews', uid),
    ]);
    if (mounted) {
      setState(() {
        _name = user['nombre'] ?? '';
        _email = user['email'] ?? '';
        _favCount = results[0];
        _bmCount = results[1];
        _reviewCount = results[2];
        _isLoading = false;
      });
    }
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: appInputBg,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Cerrar sesión', style: TextStyle(color: Colors.white)),
        content: const Text(
          '¿Estás seguro de que quieres cerrar sesión?',
          style: TextStyle(color: appTextLight),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar', style: TextStyle(color: appTextDim)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await AuthService().signOut();
              if (mounted) context.go('/login');
            },
            child: const Text('Cerrar', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBg,
      appBar: AppBar(
        backgroundColor: appBg,
        title: const Text('CineRank', style: AppStyles.appName),
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: appPrimary))
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  const SizedBox(height: 24),
                  CircleAvatar(
                    radius: 48,
                    backgroundColor: appPrimary,
                    child: Text(
                      _name.isNotEmpty ? _name[0].toUpperCase() : '?',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _name,
                    style: AppStyles.screenTitle.copyWith(fontSize: 22),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _email,
                    style: AppStyles.smallMuted.copyWith(fontSize: 13),
                  ),
                  const SizedBox(height: 28),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _StatItem(count: _favCount, label: 'Favoritos', icon: Icons.favorite),
                      _StatItem(count: _bmCount, label: 'Guardados', icon: Icons.bookmark),
                      _StatItem(count: _reviewCount, label: 'Reseñas', icon: Icons.comment),
                    ],
                  ),
                  const SizedBox(height: 32),
                  _ProfileOption(
                    icon: Icons.lock_outline,
                    title: 'Cambiar contraseña',
                    onTap: () => context.go('/cambiar-contrasena'),
                  ),
                  const SizedBox(height: 12),
                  _ProfileOption(
                    icon: Icons.fingerprint,
                    title: 'Autenticación biométrica',
                    trailing: FutureBuilder<bool>(
                      future: AuthService().isBiometricEnabled(),
                      builder: (_, snap) {
                        final enabled = snap.data ?? false;
                        return Switch(
                          value: enabled,
                          activeThumbColor: appPrimary,
                          onChanged: (val) async {
                            if (val) {
                              await AuthService().enableBiometric();
                            } else {
                              await AuthService().disableBiometric();
                            }
                            setState(() {});
                          },
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 12),
                  _ProfileOption(
                    icon: Icons.info_outline,
                    title: 'Términos y condiciones',
                    onTap: () => context.go('/terms'),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _showLogoutDialog,
                      icon: const Icon(Icons.logout, color: Colors.white),
                      label: const Text('Cerrar sesión', style: TextStyle(color: Colors.white)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent.withValues(alpha: 0.8),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
      bottomNavigationBar: CustomNavBar(
        selectedIndex: 3,
        onTap: (index) {
          switch (index) {
            case 0:
              context.goNamed('home_screen');
            case 1:
              context.goNamed('bookmarks_screen');
            case 2:
              context.goNamed('favorites_screen');
          }
        },
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final int count;
  final String label;
  final IconData icon;
  const _StatItem({required this.count, required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: appPrimary, size: 24),
        const SizedBox(height: 6),
        Text(
          count.toString(),
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(label, style: AppStyles.smallMuted.copyWith(fontSize: 11)),
      ],
    );
  }
}

class _ProfileOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback? onTap;
  final Widget? trailing;
  const _ProfileOption({required this.icon, required this.title, this.onTap, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: appInputBg,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(icon, color: appPrimary, size: 22),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                ),
              ),
              if (trailing != null)
                trailing!
              else
                const Icon(Icons.chevron_right, color: appTextDim, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}
