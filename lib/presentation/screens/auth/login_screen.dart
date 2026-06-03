import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:go_router/go_router.dart';
import 'package:local_auth/local_auth.dart';
import 'package:frutilupii/presentation/resources/colors/color.dart';
import 'package:frutilupii/presentation/resources/styles/app_styles.dart';
import 'package:frutilupii/presentation/widgets/app_label.dart';
import 'package:frutilupii/presentation/widgets/app_field.dart';
import 'package:frutilupii/presentation/widgets/button_widget.dart';
import 'package:frutilupii/presentation/widgets/google_button_widget.dart';
import 'package:frutilupii/presentation/screens/movies/home_screen.dart';
import 'package:frutilupii/services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  static const name = 'login-screen';
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _obscurePassword = true;
  bool _rememberMe = false;
  bool _isLoading = false;
  final _localAuth = LocalAuthentication();

  final _correoController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _correoController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _persistToken(String token) async {
    await AuthService.saveSessionToken(token);
  }

  Future<void> _onLogin() async {
    if (_correoController.text.trim().isEmpty ||
        _passwordController.text.isEmpty) {
      _showSnack('Completa correo y contraseña');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final res = await AuthService().login(
        _correoController.text.trim(),
        _passwordController.text,
      );
      await _persistToken(res['token']);
      if (!mounted) return;
      _showSnack('Sesión iniciada: ${res['user']['email']}');
      context.goNamed(HomeScreen.name);
    } catch (e) {
      if (!mounted) return;
      _showSnack('$e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _onGoogleSignIn() async {
    setState(() => _isLoading = true);
    try {
      final res = await AuthService().signInWithGoogle();
      await _persistToken(res['token']);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Google sign-in: ${res['user']['email']}')),
      );
      context.goNamed(HomeScreen.name);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error Google Sign-In: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _onFingerprintSignIn() async {
    final isPhone =
        defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
    if (!isPhone) {
      _showSnack('La huella solo está disponible en Android/iPhone');
      return;
    }

    setState(() => _isLoading = true);
    try {
      final canCheckBiometrics = await _localAuth.canCheckBiometrics;
      final isDeviceSupported = await _localAuth.isDeviceSupported();
      if (!canCheckBiometrics || !isDeviceSupported) {
        _showSnack('Este dispositivo no tiene biometría disponible');
        return;
      }

      final authenticated = await _localAuth.authenticate(
        localizedReason: 'Confirma tu identidad para iniciar sesión',
        biometricOnly: true,
        persistAcrossBackgrounding: true,
      );

      if (!authenticated) {
        _showSnack('Autenticación cancelada');
        return;
      }

      final biometricToken = await AuthService.readSessionToken();
      if (biometricToken == null || biometricToken.isEmpty) {
        _showSnack(
          'Primero inicia sesión con correo o Google para guardar la huella',
        );
        return;
      }

      final res = await AuthService().signInWithBiometricToken(biometricToken);
      await _persistToken(res['token']);
      if (!mounted) return;
      _showSnack('Sesión iniciada con huella');
      context.goNamed(HomeScreen.name);
    } catch (e) {
      if (!mounted) return;
      _showSnack('Error con huella: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Logo
              Image.asset(
                'lib/presentation/resources/images/Logo.png',
                width: 100,
                height: 100,
              ),
              const SizedBox(height: 6),
              const Text('Cine Rank', style: AppStyles.appName),
              const SizedBox(height: 12),

              // Bienvenida
              const Text('¡Bienvenid@ de nuevo!', style: AppStyles.screenTitle),
              const SizedBox(height: 4),
              const Text(
                'Inicia sesión para continuar',
                style: AppStyles.screenSubtitle,
              ),
              const SizedBox(height: 24),

              // Correo
              const AppLabel(text: 'Correo electrónico'),
              AppField(
                controller: _correoController,
                hint: 'ejemplo@correo.com',
                icon: Icons.mail_outline,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 12),

              // Contraseña
              const AppLabel(text: 'Contraseña'),
              AppField(
                controller: _passwordController,
                hint: '••••••••••',
                icon: Icons.lock_outline,
                obscure: _obscurePassword,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: Colors.white,
                    size: 20,
                  ),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
              const SizedBox(height: 8),

              // Recuérdame / Olvidaste contraseña
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Checkbox(
                        value: _rememberMe,
                        onChanged: (v) => setState(() => _rememberMe = v!),
                        activeColor: appPrimary,
                        side: const BorderSide(color: Colors.white),
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      const Text('Recuérdame', style: AppStyles.screenSubtitle),
                    ],
                  ),
                  GestureDetector(
                    onTap: () {},
                    child: const Text(
                      '¿Olvidaste tu contraseña?',
                      style: AppStyles.link,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Botón iniciar sesión
              AppButton(
                label: 'Iniciar sesión',
                icon: Icons.login,
                onPressed: _isLoading ? null : _onLogin,
                isLoading: _isLoading,
              ),
              const SizedBox(height: 16),

              // Divisor
              const Row(
                children: [
                  Expanded(child: Divider(color: appTextMuted, thickness: 1)),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 12),
                    child: Text('o continúa con', style: AppStyles.smallMuted),
                  ),
                  Expanded(child: Divider(color: appTextMuted, thickness: 1)),
                ],
              ),
              const SizedBox(height: 12),

              // Botón Google
              GoogleButton(onPressed: _isLoading ? null : _onGoogleSignIn),
              const SizedBox(height: 20),

              // Huella
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: appFingerprintBg,
                  shape: BoxShape.circle,
                  border: Border.all(color: appFieldBorder),
                ),
                child: IconButton(
                  icon: const Icon(
                    Icons.fingerprint,
                    color: appPrimary,
                    size: 28,
                  ),
                  onPressed: _isLoading ? null : _onFingerprintSignIn,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Iniciar sesión con huella',
                style: AppStyles.smallMuted,
              ),
              const SizedBox(height: 16),

              // ¿No tienes cuenta?
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    '¿No tienes una cuenta? ',
                    style: AppStyles.mutedText,
                  ),
                  GestureDetector(
                    onTap: () => context.pushNamed('register-screen'),
                    child: const Text(
                      'Regístrate aquí →',
                      style: AppStyles.link,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
