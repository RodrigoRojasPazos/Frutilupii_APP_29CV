import 'dart:convert';
import 'dart:io' show Platform;
import 'package:http/http.dart' as http;
import 'package:google_sign_in_all_platforms/google_sign_in_all_platforms.dart';

const String googleWebClientId = String.fromEnvironment(
  'GOOGLE_WEB_CLIENT_ID',
  defaultValue: '',
);

const String googleWebClientSecret = String.fromEnvironment(
  'GOOGLE_WEB_CLIENT_SECRET',
  defaultValue: '',
);

class AuthService {
  // Ajusta la URL si corres el backend en otra máquina/puerto.
  // Android emulator necesita 10.0.2.2 para llegar al host local.
  static final GoogleSignIn _googleSignIn = GoogleSignIn(
    params: GoogleSignInParams(
      scopes: const ['email'],
      clientId: googleWebClientId.isEmpty ? null : googleWebClientId,
      clientSecret: googleWebClientSecret.isEmpty ? null : googleWebClientSecret,
    ),
  );

  final String baseUrl;
  AuthService({String? baseUrl})
      : baseUrl = baseUrl ?? (Platform.isAndroid ? 'http://10.0.2.2:3000' : 'http://localhost:3000');

  Future<Map<String, dynamic>> register(String email, String password) async {
    final resp = await http.post(
      Uri.parse('$baseUrl/api/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'email': email, 'password': password}),
    );

    if (resp.statusCode == 200) {
      return jsonDecode(resp.body);
    }
    throw Exception('Error: ${resp.body}');
  }

  Future<Map<String, dynamic>> signInWithGoogle() async {
    final account = await _googleSignIn.signIn();
    if (account == null) throw Exception('Google sign in aborted');
    final idToken = account.idToken;
    if (idToken == null) throw Exception('No idToken from Google');

    final resp = await http.post(
      Uri.parse('$baseUrl/api/auth/google'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'idToken': idToken}),
    );

    if (resp.statusCode == 200) {
      return jsonDecode(resp.body);
    }
    throw Exception('Error: ${resp.body}');
  }
}
