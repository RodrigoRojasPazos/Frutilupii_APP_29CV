import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:google_sign_in_all_platforms/google_sign_in_all_platforms.dart';
import 'package:shared_preferences/shared_preferences.dart';


const String _clientId =
    '795361432898-8e21m8rdtv5g1aadv6dv2iibefkjko48.apps.googleusercontent.com';
const String _clientSecret = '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';

GoogleSignIn _buildGoogleSignIn() {
  if (kIsWeb) {
    return GoogleSignIn(
      params: GoogleSignInParams(
        scopes: const ['email', 'profile'],
        clientId: _clientId,
      ),
    );
  }
  return GoogleSignIn(
    params: GoogleSignInParams(
      scopes: const ['email', 'profile'],
      clientId: _clientId,
      clientSecret: _clientSecret,
    ),
  );
}

class AuthService {
  static final GoogleSignIn _googleSignIn = _buildGoogleSignIn();
  static const String _sessionTokenKey = 'biometric_session_token';

  final String baseUrl;
  AuthService({String? baseUrl})
      : baseUrl = baseUrl ?? _defaultBaseUrl();

  static String _defaultBaseUrl() {
    const envUrl = String.fromEnvironment('BACKEND_URL');
    if (envUrl.isNotEmpty) return envUrl;
    if (kIsWeb) return 'http://localhost:3000';
    if (Platform.isAndroid) return 'http://10.0.2.2:3000';
    return 'http://localhost:3000';
  }

  Future<Map<String, dynamic>> register(String email, String password) async {
    final resp = await http.post(
      Uri.parse('$baseUrl/api/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (resp.statusCode == 200) return jsonDecode(resp.body);
    throw Exception('Error al registrar: ${resp.body}');
  }

  Future<Map<String, dynamic>> login(String email, String password) async {
    final resp = await http.post(
      Uri.parse('$baseUrl/api/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (resp.statusCode == 200) return jsonDecode(resp.body);
    throw Exception('Error al iniciar sesión: ${resp.body}');
  }

  Future<Map<String, dynamic>> signInWithGoogle() async {
    final account = await _googleSignIn.signIn();
    if (account == null) throw Exception('Inicio de sesión cancelado');

    final idToken = account.idToken;
    if (idToken == null) throw Exception('No se recibió idToken de Google');

    final resp = await http.post(
      Uri.parse('$baseUrl/api/auth/google'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'idToken': idToken}),
    );
    if (resp.statusCode == 200) return jsonDecode(resp.body);
    throw Exception('Error del servidor: ${resp.body}');
  }

  Future<Map<String, dynamic>> signInWithBiometricToken(
    String biometricToken,
  ) async {
    final resp = await http.post(
      Uri.parse('$baseUrl/api/auth/biometric'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'biometricToken': biometricToken}),
    );
    if (resp.statusCode == 200) return jsonDecode(resp.body);
    throw Exception('Error del servidor: ${resp.body}');
  }

  static Future<void> saveSessionToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionTokenKey, token);
  }

  static Future<String?> readSessionToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_sessionTokenKey);
  }

  static Future<void> clearSessionToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionTokenKey);
  }
}
