// =============================================================
// INSTRUCCIONES PARA CAMBIAR ENTRE VERSIONES:
//
//   ── VERSIÓN 1: Solo UI (sin base de datos) ── COMENTADA
//   ── VERSIÓN 2: Con SQLite                  ── ACTIVA AHORA
//
// Para volver a la V1:
//   1. Comenta los imports de SQLite
//   2. Comenta el bloque VERSIÓN 2
//   3. Descomenta el bloque VERSIÓN 1
//
// Atajo VS Code: Ctrl+K Ctrl+C = comentar | Ctrl+K Ctrl+U = descomentar
// =============================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:frutilupii/presentation/resources/colors/color.dart';
import 'package:frutilupii/presentation/resources/styles/app_styles.dart';
import 'package:frutilupii/presentation/widgets/app_label.dart';
import 'package:frutilupii/presentation/widgets/app_field.dart';
import 'package:frutilupii/presentation/widgets/button_widget.dart';
import 'package:frutilupii/presentation/widgets/google_button_widget.dart';
import 'package:frutilupii/presentation/screens/movies/home_screen.dart';
// -- Imports SQLite: descomenta para V2, comenta para V1 ------
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
import 'package:frutilupii/services/auth_service.dart';
// -------------------------------------------------------------

// ╔═══════════════════════════════════════════════════════════╗
// ║  VERSIÓN 2 — Con SQLite  ◄ ACTIVA                         ║
// ╚═══════════════════════════════════════════════════════════╝

class DatabaseHelper {
  static Database? _db;

  static Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  static Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, 'frutilupii.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE usuarios (
            id         INTEGER PRIMARY KEY AUTOINCREMENT,
            nombre     TEXT    NOT NULL,
            apellido   TEXT    NOT NULL,
            correo     TEXT    NOT NULL UNIQUE,
            password   TEXT    NOT NULL,
            created_at TEXT    NOT NULL
          )
        ''');
      },
    );
  }

  static Future<int> insertUsuario(Map<String, dynamic> usuario) async {
    final db = await database;
    return db.insert(
      'usuarios',
      usuario,
      conflictAlgorithm: ConflictAlgorithm.abort,
    );
  }

  static Future<bool> correoExiste(String correo) async {
    final db = await database;
    final result = await db.query(
      'usuarios',
      where: 'correo = ?',
      whereArgs: [correo],
      limit: 1,
    );
    return result.isNotEmpty;
  }
}

class RegisterScreen extends StatefulWidget {
  static const name = 'register-screen';
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _acceptTerms = false;
  bool _isLoading = false;

  final _nombreController = TextEditingController();
  final _apellidoController = TextEditingController();
  final _correoController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _nombreController.dispose();
    _apellidoController.dispose();
    _correoController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _onCrearCuenta() async {
    if (_nombreController.text.trim().isEmpty ||
        _apellidoController.text.trim().isEmpty ||
        _correoController.text.trim().isEmpty ||
        _passwordController.text.isEmpty) {
      _showSnack('Completa todos los campos');
      return;
    }
    if (!_acceptTerms) {
      _showSnack('Acepta los Términos y Condiciones');
      return;
    }
    if (_passwordController.text != _confirmPasswordController.text) {
      _showSnack('Las contraseñas no coinciden');
      return;
    }

    setState(() => _isLoading = true);

    final auth = AuthService();
    try {
      final res = await auth.register(
        _correoController.text.trim(),
        _passwordController.text,
      );
      if (!mounted) return;
      _showSnack('¡Cuenta creada: ${res['user']['email']}!');
      context.pushNamed('login-screen');
    } catch (e) {
      _showSnack('Error al crear la cuenta: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _onGoogleSignIn() async {
    setState(() => _isLoading = true);
    final auth = AuthService();
    try {
      final res = await auth.signInWithGoogle();
      await AuthService.saveSessionToken(res['token']);
      if (!mounted) return;
      _showSnack('Google sign-in: ${res['user']['email']}');
      context.goNamed(HomeScreen.name);
    } catch (e) {
      _showSnack('Error Google Sign-In: $e');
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
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Botón regresar
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => context.pop(),
                  padding: EdgeInsets.zero,
                ),
              ),

              // Logo
              Image.asset(
                'lib/presentation/resources/images/Logo.png',
                width: 80,
                height: 80,
              ),
              const SizedBox(height: 8),

              // Título
              const Text('Crear cuenta', style: AppStyles.screenTitle),
              const SizedBox(height: 2),
              const Text(
                'Completa tus datos para registrarte',
                style: AppStyles.screenSubtitle,
              ),
              const SizedBox(height: 12),

              // Campos
              const AppLabel(text: 'Nombre'),
              AppField(
                controller: _nombreController,
                hint: 'Tu nombre',
                icon: Icons.person_outline,
              ),
              const SizedBox(height: 8),
              const AppLabel(text: 'Apellido'),
              AppField(
                controller: _apellidoController,
                hint: 'Tu apellido',
                icon: Icons.person_outline,
              ),
              const SizedBox(height: 8),
              const AppLabel(text: 'Correo electrónico'),
              AppField(
                controller: _correoController,
                hint: 'ejemplo@correo.com',
                icon: Icons.mail_outline,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 8),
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
              const AppLabel(text: 'Confirmar contraseña'),
              AppField(
                controller: _confirmPasswordController,
                hint: '••••••••••',
                icon: Icons.lock_outline,
                obscure: _obscureConfirmPassword,
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscureConfirmPassword
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: Colors.white,
                    size: 20,
                  ),
                  onPressed: () => setState(
                    () => _obscureConfirmPassword = !_obscureConfirmPassword,
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // Términos
              Row(
                children: [
                  Checkbox(
                    value: _acceptTerms,
                    onChanged: (v) => setState(() => _acceptTerms = v!),
                    activeColor: appPrimary,
                    side: const BorderSide(color: Colors.white),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  const Text('Acepto los ', style: AppStyles.screenSubtitle),
                  GestureDetector(
                    onTap: () => context.pushNamed('terms-screen'),
                    child: const Text(
                      'Términos y Condiciones',
                      style: AppStyles.link,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Botón crear cuenta
              AppButton(
                label: 'Crear cuenta',
                icon: Icons.person_add_outlined,
                onPressed: _onCrearCuenta,
                isLoading: _isLoading,
              ),
              const SizedBox(height: 12),
              GoogleButton(onPressed: _isLoading ? null : _onGoogleSignIn),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('¿Ya tienes cuenta? ', style: AppStyles.mutedText),
                  GestureDetector(
                    onTap: () => context.pushNamed('login-screen'),
                    child: const Text('Inicia sesión →', style: AppStyles.link),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

// ╔═══════════════════════════════════════════════════════════╗
// ║  FIN VERSIÓN 2                                            ║
// ╚═══════════════════════════════════════════════════════════╝


/*
// ╔═══════════════════════════════════════════════════════════╗
// ║  VERSIÓN 1 — Solo UI (sin base de datos)                  ║
// ╚═══════════════════════════════════════════════════════════╝
class RegisterScreen extends StatefulWidget {
  static const name = 'register-screen';
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  bool _obscurePassword        = true;
  bool _obscureConfirmPassword = true;
  bool _acceptTerms            = false;

  final _nombreController          = TextEditingController();
  final _apellidoController        = TextEditingController();
  final _correoController          = TextEditingController();
  final _passwordController        = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  void dispose() {
    _nombreController.dispose();
    _apellidoController.dispose();
    _correoController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _onCrearCuenta() {
    if (!_acceptTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Acepta los Términos y Condiciones')));
      return;
    }
    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Las contraseñas no coinciden')));
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => context.pop(),
                  padding: EdgeInsets.zero,
                ),
              ),
              Image.asset('lib/presentation/resources/images/Logo.png', width: 80, height: 80),
              const SizedBox(height: 8),
              const Text('Crear cuenta', style: AppStyles.screenTitle),
              const SizedBox(height: 2),
              const Text('Completa tus datos para registrarte', style: AppStyles.screenSubtitle),
              const SizedBox(height: 12),
              const AppLabel(text: 'Nombre'),
              AppField(controller: _nombreController, hint: 'Tu nombre', icon: Icons.person_outline),
              const SizedBox(height: 8),
              const AppLabel(text: 'Apellido'),
              AppField(controller: _apellidoController, hint: 'Tu apellido', icon: Icons.person_outline),
              const SizedBox(height: 8),
              const AppLabel(text: 'Correo electrónico'),
              AppField(controller: _correoController, hint: 'ejemplo@correo.com',
                  icon: Icons.mail_outline, keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 8),
              const AppLabel(text: 'Contraseña'),
              AppField(
                controller: _passwordController,
                hint: '••••••••••',
                icon: Icons.lock_outline,
                obscure: _obscurePassword,
                suffixIcon: IconButton(
                  icon: Icon(_obscurePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      color: Colors.white, size: 20),
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
              const SizedBox(height: 8),
              const AppLabel(text: 'Confirmar contraseña'),
              AppField(
                controller: _confirmPasswordController,
                hint: '••••••••••',
                icon: Icons.lock_outline,
                obscure: _obscureConfirmPassword,
                suffixIcon: IconButton(
                  icon: Icon(_obscureConfirmPassword ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      color: Colors.white, size: 20),
                  onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Checkbox(
                    value: _acceptTerms,
                    onChanged: (v) => setState(() => _acceptTerms = v!),
                    activeColor: appPrimary,
                    side: const BorderSide(color: Colors.white),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  const Text('Acepto los ', style: AppStyles.screenSubtitle),
                  GestureDetector(
                    onTap: () => context.pushNamed('terms-screen'),
                    child: const Text('Términos y Condiciones', style: AppStyles.link),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              AppButton(
                label: 'Crear cuenta',
                icon: Icons.person_add_outlined,
                onPressed: _onCrearCuenta,
              ),
              const SizedBox(height: 8),
              const Row(children: [
                Expanded(child: Divider(color: appTextMuted, thickness: 1)),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: Text('o continúa con', style: AppStyles.smallMuted),
                ),
                Expanded(child: Divider(color: appTextMuted, thickness: 1)),
              ]),
              const SizedBox(height: 8),
              GoogleButton(onPressed: () {}),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('¿Ya tienes cuenta? ', style: AppStyles.mutedText),
                  GestureDetector(
                    onTap: () => context.pushNamed('login-screen'),
                    child: const Text('Inicia sesión →', style: AppStyles.link),
                  ),
                ],
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}
// ╔═══════════════════════════════════════════════════════════╗
// ║  FIN VERSIÓN 1                                            ║
// ╚═══════════════════════════════════════════════════════════╝
*/