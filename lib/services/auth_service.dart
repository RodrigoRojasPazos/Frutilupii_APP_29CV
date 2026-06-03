import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import 'package:google_sign_in_all_platforms/google_sign_in_all_platforms.dart';

// 🔑 PON AQUÍ TUS CREDENCIALES DE GOOGLE CLOUD CONSOLE
const String _clientId     = '866407671122-ukfmaurhbqkhgchid1mocb1krbn7fglb.apps.googleusercontent.com';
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

  final String baseUrl;
  AuthService({String? baseUrl})
      : baseUrl = baseUrl ?? 'http://localhost:3000';

  Future<Map<String, dynamic>> register(String email, String password) async {
    final resp = await http.post(
      Uri.parse('$baseUrl/api/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );
    if (resp.statusCode == 200) return jsonDecode(resp.body);
    throw Exception('Error al registrar: ${resp.body}');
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
}