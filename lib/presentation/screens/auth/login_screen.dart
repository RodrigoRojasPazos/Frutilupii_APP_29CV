import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:frutilupii/presentation/resources/colors/color.dart';
import 'package:frutilupii/presentation/resources/styles/app_styles.dart';
import 'package:frutilupii/presentation/widgets/app_label.dart';
import 'package:frutilupii/presentation/widgets/app_field.dart';
import 'package:frutilupii/presentation/widgets/button_widget.dart';
import 'package:frutilupii/presentation/widgets/google_button_widget.dart';

class LoginScreen extends StatefulWidget {
  static const name = 'login-screen';
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _obscurePassword = true;
  bool _rememberMe      = false;

  final _correoController   = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _correoController.dispose();
    _passwordController.dispose();
    super.dispose();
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

              // Logo
              Image.asset('lib/presentation/resources/images/Logo.png', width: 100, height: 100),
              const SizedBox(height: 6),
<<<<<<< Updated upstream
              const Text('Frutilupii', style: AppStyles.appName),
=======
              const Text('Cine Rank',
                  style: TextStyle(
                      color: appPrimary, fontSize: 12,
                      letterSpacing: 2, fontWeight: FontWeight.w500)),
>>>>>>> Stashed changes
              const SizedBox(height: 12),

              // Bienvenida
              const Text('¡Bienvenid@ de nuevo!', style: AppStyles.screenTitle),
              const SizedBox(height: 4),
              const Text('Inicia sesión para continuar', style: AppStyles.screenSubtitle),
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
                    _obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    color: Colors.white, size: 20,
                  ),
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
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
                    child: const Text('¿Olvidaste tu contraseña?', style: AppStyles.link),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Botón iniciar sesión
              AppButton(label: 'Iniciar sesión', icon: Icons.login, onPressed: () {}),
              const SizedBox(height: 16),

              // Divisor
              const Row(children: [
                Expanded(child: Divider(color: appTextMuted, thickness: 1)),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text('o continúa con', style: AppStyles.smallMuted),
                ),
                Expanded(child: Divider(color: appTextMuted, thickness: 1)),
              ]),
              const SizedBox(height: 12),

              // Botón Google
              GoogleButton(onPressed: () {}),
              const SizedBox(height: 20),

              // Huella
              Container(
                width: 54, height: 54,
                decoration: BoxDecoration(
                  color: appFingerprintBg,
                  shape: BoxShape.circle,
                  border: Border.all(color: appFieldBorder),
                ),
                child: IconButton(
                  icon: const Icon(Icons.fingerprint, color: appPrimary, size: 28),
                  onPressed: () {},
                ),
              ),
              const SizedBox(height: 6),
              const Text('Iniciar sesión con huella', style: AppStyles.smallMuted),
              const SizedBox(height: 16),

              // ¿No tienes cuenta?
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('¿No tienes una cuenta? ', style: AppStyles.mutedText),
                  GestureDetector(
                    onTap: () => context.pushNamed('register-screen'),
                    child: const Text('Regístrate aquí →', style: AppStyles.link),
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
