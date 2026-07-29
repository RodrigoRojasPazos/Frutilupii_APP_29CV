import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'database_service.dart';

class AuthService {
  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
  );

  Future<Map<String, dynamic>> login(String email, String password) async {
    final db = DatabaseService();
    final user = await db.getUserByEmail(email);
    if (user == null) throw Exception('Credenciales incorrectas');
    if (user['password'] != password) throw Exception('Credenciales incorrectas');
    await _saveSession(user);
    return {'user': user, 'token': ''};
  }

  Future<Map<String, dynamic>> register(String email, String password, String nombre) async {
    final db = DatabaseService();
    final existing = await db.getUserByEmail(email);
    if (existing != null) throw Exception('Este correo ya está registrado');
    final id = await db.insertUser({
      'email': email,
      'password': password,
      'nombre': nombre,
    });
    final user = {'id': id.toString(), 'email': email, 'nombre': nombre, 'password': password};
    await _saveSession(user);
    return {'user': user, 'token': ''};
  }

  Future<Map<String, dynamic>> signInWithGoogle() async {
    await _googleSignIn.signOut();
    final account = await _googleSignIn.signIn();
    if (account == null) throw Exception('Inicio de sesión cancelado');

    final db = DatabaseService();
    final email = account.email;
    var user = await db.getUserByEmail(email);
    if (user == null) {
      final id = await db.insertUser({
        'email': email,
        'nombre': account.displayName ?? email.split('@').first,
        'password': '',
      });
      user = {'id': id.toString(), 'email': email, 'nombre': account.displayName ?? email.split('@').first};
    }
    await _saveSession(user);
    return {'user': user, 'token': ''};
  }

  Future<Map<String, dynamic>> loginWithName(String name) async {
    final db = DatabaseService();
    var user = await db.getUserByName(name);
    if (user == null) {
      final id = await db.insertUser({
        'email': '$name@local',
        'nombre': name,
        'password': '',
      });
      user = {'id': id.toString(), 'email': '$name@local', 'nombre': name};
    }
    await _saveSession(user);
    return {'user': user, 'token': ''};
  }

  Future<void> _saveSession(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_id', user['id'].toString());
    await prefs.setString('user_email', user['email'] ?? '');
    await prefs.setString('user_name', user['nombre'] ?? '');
    if (user['photo_url'] != null && (user['photo_url'] as String).isNotEmpty) {
      await prefs.setString('user_photo', user['photo_url']);
    }
  }

  Future<Map<String, dynamic>?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getString('user_id');
    if (id == null) return null;
    return {
      'id': id,
      'email': prefs.getString('user_email') ?? '',
      'nombre': prefs.getString('user_name') ?? '',
    };
  }

  Future<void> enableBiometric() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('biometric_enabled', true);
  }

  Future<bool> isBiometricEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('biometric_enabled') ?? false;
  }

  Future<void> disableBiometric() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('biometric_enabled');
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_id');
    await prefs.remove('user_email');
    await prefs.remove('user_name');
    await prefs.remove('biometric_enabled');
    await prefs.remove('user_photo');
  }

  Future<void> changePassword(String currentPassword, String newPassword) async {
    final user = await getCurrentUser();
    if (user == null) throw Exception('No hay sesión activa');
    final db = DatabaseService();
    final userId = int.tryParse(user['id'].toString()) ?? 0;
    final dbUser = await db.getUserById(userId);
    if (dbUser == null) throw Exception('Usuario no encontrado');
    if (dbUser['password'] != currentPassword) {
      throw Exception('La contraseña actual es incorrecta');
    }
    await db.updatePassword(userId, newPassword);
  }

  Future<void> updateProfilePhoto(String photoPath) async {
    final user = await getCurrentUser();
    if (user == null) throw Exception('No hay sesión activa');
    final db = DatabaseService();
    final userId = int.tryParse(user['id'].toString()) ?? 0;
    await db.updatePhoto(userId, photoPath);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_photo', photoPath);
  }

  Future<String?> getProfilePhoto() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('user_photo');
  }
}
