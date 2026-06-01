// =============================================================
// INSTRUCCIONES PARA CAMBIAR ENTRE VERSIONES:
//
// Este archivo contiene DOS versiones de la pantalla de registro:
//
//   ── VERSIÓN 1: Solo UI (sin base de datos) ── ACTIVA AHORA
//   ── VERSIÓN 2: Con SQLite                  ── COMENTADA
//
// Para activar la V2 (SQLite):
//   1. Descomenta las líneas de imports de SQLite (líneas 18-19)
//   2. Descomenta el bloque "// ── VERSIÓN 2" (busca ese texto)
//   3. Comenta el bloque "// ── VERSIÓN 1" (busca ese texto)
//   4. Agrega en pubspec.yaml:
//        sqflite: ^2.3.3
//        path: ^1.9.0
//   5. Corre: flutter pub get
//
// Para volver a la V1:
//   1. Comenta los imports de SQLite (líneas 18-19)
//   2. Comenta el bloque "// ── VERSIÓN 2"
//   3. Descomenta el bloque "// ── VERSIÓN 1"
//   No necesitas cambiar el pubspec.yaml
//
// Atajo en VS Code para comentar/descomentar bloque seleccionado:
//   Ctrl + K  luego  Ctrl + C  → comentar
//   Ctrl + K  luego  Ctrl + U  → descomentar
// =============================================================

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
// -- Imports SQLite: descomenta para V2, comenta para V1 ------
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart' as p;
// -------------------------------------------------------------

// ── Paleta de colores (misma que login) ───────────────────
const _bg          = Color(0xFF060A2D);
const _primary     = Color(0xFFD5782F);
const _inputBg     = Color(0xFF424669);
const _fieldBorder = Color(0xFF9296B7);
const _textMuted   = Color(0xFF9296B7);
const _textDim     = Color(0xFF676F9D);
const _textLight   = Color(0xFFC8CADC);
// ──────────────────────────────────────────────────────────


// ╔═══════════════════════════════════════════════════════════╗
// ║  VERSIÓN 2 — Con SQLite                                   ║
// ║  Descomenta este bloque y comenta el bloque V1            ║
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
    return db.insert('usuarios', usuario,
        conflictAlgorithm: ConflictAlgorithm.abort);
  }

  static Future<bool> correoExiste(String correo) async {
    final db = await database;
    final result = await db.query('usuarios',
        where: 'correo = ?', whereArgs: [correo], limit: 1);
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
  bool _obscurePassword        = true;
  bool _obscureConfirmPassword = true;
  bool _acceptTerms            = false;
  bool _isLoading              = false;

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

    try {
      final existe = await DatabaseHelper.correoExiste(_correoController.text.trim());
      if (existe) {
        _showSnack('Este correo ya está registrado');
        return;
      }

      await DatabaseHelper.insertUsuario({
        'nombre'    : _nombreController.text.trim(),
        'apellido'  : _apellidoController.text.trim(),
        'correo'    : _correoController.text.trim(),
        'password'  : _passwordController.text,
        'created_at': DateTime.now().toIso8601String(),
      });

      if (!mounted) return;
      _showSnack('¡Cuenta creada exitosamente!');
      context.pushNamed('login-screen');
    } catch (e) {
      _showSnack('Error al crear la cuenta: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnack(String msg) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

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
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => context.pop(),
                ),
              ),
              Image.asset('assets/images/Logo.png', width: 100, height: 100),
              const SizedBox(height: 6),
              const Text('MP072',
                  style: TextStyle(color: _primary, fontSize: 12,
                      letterSpacing: 2, fontWeight: FontWeight.w500)),
              const SizedBox(height: 12),
              const Text('Crear cuenta',
                  style: TextStyle(color: Colors.white, fontSize: 22,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              const Text('Completa tus datos para registrarte',
                  style: TextStyle(color: _textMuted, fontSize: 14)),
              const SizedBox(height: 24),
              _buildLabel('Nombre'),
              _buildField(controller: _nombreController, hint: 'Tu nombre', icon: Icons.person_outline),
              const SizedBox(height: 12),
              _buildLabel('Apellido'),
              _buildField(controller: _apellidoController, hint: 'Tu apellido', icon: Icons.person_outline),
              const SizedBox(height: 12),
              _buildLabel('Correo electrónico'),
              _buildField(controller: _correoController, hint: 'ejemplo@correo.com',
                  icon: Icons.mail_outline, keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 12),
              _buildLabel('Contraseña'),
              _buildField(
                controller: _passwordController,
                hint: '••••••••••',
                icon: Icons.lock_outline,
                obscure: _obscurePassword,
                suffixIcon: IconButton(
                  icon: Icon(_obscurePassword
                      ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      color: Colors.white, size: 20),
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
              const SizedBox(height: 12),
              _buildLabel('Confirmar contraseña'),
              _buildField(
                controller: _confirmPasswordController,
                hint: '••••••••••',
                icon: Icons.lock_outline,
                obscure: _obscureConfirmPassword,
                suffixIcon: IconButton(
                  icon: Icon(_obscureConfirmPassword
                      ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      color: Colors.white, size: 20),
                  onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Checkbox(
                    value: _acceptTerms,
                    onChanged: (v) => setState(() => _acceptTerms = v!),
                    activeColor: _primary,
                    side: const BorderSide(color: Colors.white),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  const Text('Acepto los ', style: TextStyle(color: _textMuted, fontSize: 13)),
                  GestureDetector(
                    onTap: () {},
                    child: const Text('Términos y Condiciones',
                        style: TextStyle(color: _primary, fontSize: 13, fontWeight: FontWeight.w500)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _onCrearCuenta,
                  icon: _isLoading
                      ? const SizedBox(width: 20, height: 20,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.person_add_outlined, size: 20),
                  label: Text(_isLoading ? 'Creando...' : 'Crear cuenta',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('¿Ya tienes cuenta? ', style: TextStyle(color: _textDim, fontSize: 13)),
                  GestureDetector(
                    onTap: () => context.pushNamed('login-screen'),
                    child: const Text('Inicia sesión →',
                        style: TextStyle(color: _primary, fontSize: 13)),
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

  Widget _buildLabel(String text) => Align(
        alignment: Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(text, style: const TextStyle(color: _textMuted, fontSize: 12)),
        ),
      );

  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    TextInputType? keyboardType,
    Widget? suffixIcon,
  }) =>
      Container(
        height: 48,
        margin: const EdgeInsets.only(top: 2),
        decoration: BoxDecoration(
          color: _inputBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _fieldBorder),
        ),
        child: TextField(
          controller: controller,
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

// ╔═══════════════════════════════════════════════════════════╗
// ║  FIN VERSIÓN 2                                            ║
// ╚═══════════════════════════════════════════════════════════╝

/*
// ╔═══════════════════════════════════════════════════════════╗
// ║  VERSIÓN 1 — Solo UI (sin base de datos)  ◄ ACTIVA        ║
// ║  Comenta este bloque para activar la V2                   ║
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
    // TODO: conectar con base de datos (usa la V2 para eso)
    if (!_acceptTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Acepta los Términos y Condiciones')),
      );
      return;
    }
    if (_passwordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Las contraseñas no coinciden')),
      );
      return;
    }
  }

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

              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back, color: Colors.white),
                  onPressed: () => context.pop(),
                ),
              ),
              Image.asset('assets/images/Logo.png', width: 100, height: 100),
              const SizedBox(height: 6),
              const Text('MP072',
                  style: TextStyle(color: _primary, fontSize: 12,
                      letterSpacing: 2, fontWeight: FontWeight.w500)),
              const SizedBox(height: 12),
              const Text('Crear cuenta',
                  style: TextStyle(color: Colors.white, fontSize: 22,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              const Text('Completa tus datos para registrarte',
                  style: TextStyle(color: _textMuted, fontSize: 14)),
              const SizedBox(height: 24),
              _buildLabel('Nombre'),
              _buildField(controller: _nombreController, hint: 'Tu nombre', icon: Icons.person_outline),
              const SizedBox(height: 12),
              _buildLabel('Apellido'),
              _buildField(controller: _apellidoController, hint: 'Tu apellido', icon: Icons.person_outline),
              const SizedBox(height: 12),
              _buildLabel('Correo electrónico'),
              _buildField(controller: _correoController, hint: 'ejemplo@correo.com',
                  icon: Icons.mail_outline, keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 12),
              _buildLabel('Contraseña'),
              _buildField(
                controller: _passwordController,
                hint: '••••••••••',
                icon: Icons.lock_outline,
                obscure: _obscurePassword,
                suffixIcon: IconButton(
                  icon: Icon(_obscurePassword
                      ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      color: Colors.white, size: 20),
                  onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
              const SizedBox(height: 12),
              _buildLabel('Confirmar contraseña'),
              _buildField(
                controller: _confirmPasswordController,
                hint: '••••••••••',
                icon: Icons.lock_outline,
                obscure: _obscureConfirmPassword,
                suffixIcon: IconButton(
                  icon: Icon(_obscureConfirmPassword
                      ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                      color: Colors.white, size: 20),
                  onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Checkbox(
                    value: _acceptTerms,
                    onChanged: (v) => setState(() => _acceptTerms = v!),
                    activeColor: _primary,
                    side: const BorderSide(color: Colors.white),
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  const Text('Acepto los ', style: TextStyle(color: _textMuted, fontSize: 13)),
                  GestureDetector(
                    onTap: () {},
                    child: const Text('Términos y Condiciones',
                        style: TextStyle(color: _primary, fontSize: 13,
                            fontWeight: FontWeight.w500)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _onCrearCuenta,
                  icon: const Icon(Icons.person_add_outlined, size: 20),
                  label: const Text('Crear cuenta',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('¿Ya tienes cuenta? ', style: TextStyle(color: _textDim, fontSize: 13)),
                  GestureDetector(
                    onTap: () => context.pushNamed('login-screen'),
                    child: const Text('Inicia sesión →',
                        style: TextStyle(color: _primary, fontSize: 13)),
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

  Widget _buildLabel(String text) => Align(
        alignment: Alignment.centerLeft,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(text, style: const TextStyle(color: _textMuted, fontSize: 12)),
        ),
      );

  Widget _buildField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    TextInputType? keyboardType,
    Widget? suffixIcon,
  }) =>
      Container(
        height: 48,
        margin: const EdgeInsets.only(top: 2),
        decoration: BoxDecoration(
          color: _inputBg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: _fieldBorder),
        ),
        child: TextField(
          controller: controller,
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
// ╔═══════════════════════════════════════════════════════════╗
// ║  FIN VERSIÓN 1                                            ║
// ╚═══════════════════════════════════════════════════════════╝
*/