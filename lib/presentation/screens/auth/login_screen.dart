import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:local_auth/local_auth.dart';
import 'package:frutilupii/presentation/resources/colors/color.dart';
import 'package:frutilupii/presentation/widgets/app_label.dart';
import 'package:frutilupii/presentation/widgets/app_field.dart';
import 'package:frutilupii/presentation/widgets/button_widget.dart';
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
  bool _rememberMe      = false;
  bool _isLoading       = false;

  final _correoController   = TextEditingController();
  final _passwordController = TextEditingController();
  final _localAuth          = LocalAuthentication();

  @override
  void dispose() {
    _correoController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _loginWithBiometrics() async {
    try {
      final user = await AuthService().getCurrentUser();
      if (user == null) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Primero inicia sesión con tu correo')),
        );
        return;
      }

      final canCheck         = await _localAuth.canCheckBiometrics;
      final isDeviceSupported = await _localAuth.isDeviceSupported();

      if (!canCheck || !isDeviceSupported) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Huella no disponible en este dispositivo')),
        );
        return;
      }

      final authenticated = await _localAuth.authenticate(
        localizedReason: 'Usa tu huella para iniciar sesión en CineRank',
        options: const AuthenticationOptions(biometricOnly: true),
      );

      if (authenticated && mounted) {
        await AuthService().enableBiometric();
        context.goNamed(HomeScreen.name);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al autenticar: $e')),
      );
    }
  }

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

              const SizedBox(height: 16),

              // Logo
              Image.asset('lib/presentation/resources/images/Logo.png',
                  width: 100, height: 100),
              const SizedBox(height: 12),

              // CineRank
              const Text('CineRank',
                  style: TextStyle(
                      color: appPrimary, fontSize: 12,
                      letterSpacing: 4, fontWeight: FontWeight.w500)),
              const SizedBox(height: 16),

              // Bienvenida
              const Text('¡Bienvenid@ de nuevo!',
                  style: TextStyle(
                      color: Colors.white, fontSize: 22,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              const Text('Inicia sesión para continuar',
                  style: TextStyle(color: appTextMuted, fontSize: 14)),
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
                    color: Colors.white, size: 20,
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
                      const Text('Recuérdame',
                          style: TextStyle(color: appTextMuted, fontSize: 13)),
                    ],
                  ),
                  GestureDetector(
                    onTap: () {},
                    child: const Text('¿Olvidaste tu contraseña?',
                        style: TextStyle(color: appPrimary, fontSize: 13)),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Botón iniciar sesión
              AppButton(
                label: 'Iniciar sesión',
                icon: Icons.login,
                isLoading: _isLoading,
                onPressed: _isLoading ? null : () async {
                  final correo = _correoController.text.trim();
                  final pass   = _passwordController.text;

                  if (correo.isEmpty || pass.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Completa todos los campos')),
                    );
                    return;
                  }
                  if (!RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$').hasMatch(correo)) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Ingresa un correo válido')),
                    );
                    return;
                  }

                  setState(() => _isLoading = true);
                  final messenger = ScaffoldMessenger.of(context);
                  final router    = GoRouter.of(context);

                  try {
                    await AuthService().login(
                      _correoController.text.trim(),
                      _passwordController.text,
                    );
                    if (!mounted) return;
                    messenger.showSnackBar(
                      const SnackBar(content: Text('Inicio de sesión exitoso')),
                    );
                    router.goNamed(HomeScreen.name);
                  } catch (e) {
                    if (!mounted) return;
                    messenger.showSnackBar(
                      SnackBar(content: Text('Error: ${e.toString().replaceFirst('Exception: ', '')}')),
                    );
                  } finally {
                    if (mounted) setState(() => _isLoading = false);
                  }
                },
              ),
              const SizedBox(height: 16),

              // Divisor
              const Row(children: [
                Expanded(child: Divider(color: appTextMuted, thickness: 1)),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text('o continúa con',
                      style: TextStyle(color: appTextDim, fontSize: 12)),
                ),
                Expanded(child: Divider(color: appTextMuted, thickness: 1)),
              ]),
              const SizedBox(height: 12),

              // Botón Google
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: _isLoading
                      ? null
                      : () async {
                          setState(() => _isLoading = true);

                          // Captura context antes del await
                          final messenger = ScaffoldMessenger.of(context);
                          final router    = GoRouter.of(context);

                          try {
                            final res = await AuthService().signInWithGoogle();
                            if (!mounted) return;
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text('Google sign-in: ${res['user']['email']}'),
                              ),
                            );
                            router.goNamed(HomeScreen.name);
                          } catch (e) {
                            if (!mounted) return;
                            messenger.showSnackBar(
                              SnackBar(content: Text('Error Google Sign-In: $e')),
                            );
                          } finally {
                            if (mounted) setState(() => _isLoading = false);
                          }
                        },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: appFieldBorder),
                    backgroundColor: appInputBg,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.network('https://www.google.com/favicon.ico',
                          width: 20, height: 20),
                      const SizedBox(width: 10),
                      const Text('Google',
                          style: TextStyle(
                              color: appTextLight,
                              fontSize: 15,
                              fontWeight: FontWeight.w500)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Huella
              Container(
                width: 54, height: 54,
                decoration: BoxDecoration(
                  color: const Color(0xFF161B27),
                  shape: BoxShape.circle,
                  border: Border.all(color: appFieldBorder),
                ),
                child: IconButton(
                  icon: const Icon(Icons.fingerprint,
                      color: appPrimary, size: 28),
                  onPressed: _loginWithBiometrics,
                ),
              ),
              const SizedBox(height: 6),
              const Text('Iniciar sesión con huella',
                  style: TextStyle(color: appTextDim, fontSize: 12)),
              const SizedBox(height: 16),

              // ¿No tienes cuenta?
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('¿No tienes una cuenta? ',
                      style: TextStyle(color: appTextDim, fontSize: 13)),
                  GestureDetector(
                    onTap: () => context.pushNamed('register-screen'),
                    child: const Text('Regístrate aquí →',
                        style: TextStyle(color: appPrimary, fontSize: 13)),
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