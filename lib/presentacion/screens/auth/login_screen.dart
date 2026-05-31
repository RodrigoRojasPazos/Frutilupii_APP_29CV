import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

// ── Paleta de colores ──────────────────────────────────────
const _bg          = Color(0xFF060A2D);
const _primary     = Color(0xFFD5782F);
const _inputBg     = Color(0xFF424669);
const _fieldBorder = Color(0xFF9296B7);
const _textMuted   = Color(0xFF9296B7);
const _textDim     = Color(0xFF676F9D);
const _textLight   = Color(0xFFC8CADC);
// ───────────────────────────────────────────────────────────

class LoginScreen extends StatefulWidget {
  static const name = 'login-screen';
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _obscurePassword = true;
  bool _rememberMe = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [

              // Logo
              Image.asset('assets/images/Logo.png', width: 100, height: 100),
              const SizedBox(height: 6),
              const Text('NOMBRE',
                  style: TextStyle(
                      color: _primary, fontSize: 12,
                      letterSpacing: 2, fontWeight: FontWeight.w500)),
              const SizedBox(height: 12),

              // Bienvenida
              const Text('¡Bienvenid@ de nuevo!',
                  style: TextStyle(
                      color: Colors.white, fontSize: 22,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              const Text('Inicia sesión para continuar',
                  style: TextStyle(color: _textMuted, fontSize: 14)),
              const SizedBox(height: 24),

              // Correo
              _buildLabel('Correo electrónico'),
              _buildField(
                hint: 'ejemplo@correo.com',
                icon: Icons.mail_outline,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 12),

              // Contraseña
              _buildLabel('Contraseña'),
              _buildField(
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
                        activeColor: _primary,
                        side: const BorderSide(color: Colors.white),
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      const Text('Recuérdame',
                          style: TextStyle(color: _textMuted, fontSize: 13)),
                    ],
                  ),
                  GestureDetector(
                    onTap: () {},
                    child: const Text('¿Olvidaste tu contraseña?',
                        style: TextStyle(color: _primary, fontSize: 13)),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Botón iniciar sesión
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.login, size: 20),
                  label: const Text('Iniciar sesión',
                      style: TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w500)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Divisor
              const Row(children: [
                Expanded(child: Divider(color: _textMuted, thickness: 1)),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text('o continúa con',
                      style: TextStyle(color: _textDim, fontSize: 12)),
                ),
                Expanded(child: Divider(color: _textMuted, thickness: 1)),
              ]),
              const SizedBox(height: 12),

              // Botón Google
              SizedBox(
                width: double.infinity,
                height: 50,
                child: OutlinedButton(
                  onPressed: () {},
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: _fieldBorder),
                    backgroundColor: _inputBg,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.network(
                          'https://www.google.com/favicon.ico',
                          width: 20, height: 20),
                      const SizedBox(width: 10),
                      const Text('Google',
                          style: TextStyle(
                              color: _textLight,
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
                  border: Border.all(color: _fieldBorder),
                ),
                child: IconButton(
                  icon: const Icon(Icons.fingerprint,
                      color: _primary, size: 28),
                  onPressed: () {},
                ),
              ),
              const SizedBox(height: 6),
              const Text('Iniciar sesión con huella',
                  style: TextStyle(color: _textDim, fontSize: 12)),
              const SizedBox(height: 16),

              // ¿No tienes cuenta?
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('¿No tienes una cuenta? ',
                      style: TextStyle(color: _textDim, fontSize: 13)),
                  GestureDetector(
                    onTap: () => context.pushNamed('register-screen'),
                    child: const Text('Regístrate aquí →',
                        style: TextStyle(color: _primary, fontSize: 13)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) => Align(
        alignment: Alignment.centerLeft,
        child: Text(text,
            style: const TextStyle(color: _textMuted, fontSize: 12)),
      );

  Widget _buildField({
    required String hint,
    required IconData icon,
    bool obscure = false,
    TextInputType? keyboardType,
    Widget? suffixIcon,
  }) =>
      Container(
        height: 48,
        margin: const EdgeInsets.only(top: 6),
        decoration: BoxDecoration(
          color: _inputBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _fieldBorder),
        ),
        child: TextField(
          obscureText: obscure,
          keyboardType: keyboardType,
          style: const TextStyle(color: Colors.white, fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: _textLight),
            prefixIcon: Icon(icon, color: Colors.white, size: 18),
            suffixIcon: suffixIcon,
            border: InputBorder.none,
            contentPadding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      );
}