import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

/// Talks to the Bluewell backend. 10.0.2.2 is your computer, seen from the
/// Android emulator.
class Api {
  static const base = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.0.2.2:3000',
  );
  static String? token;
  static const _storage = FlutterSecureStorage();

  /// Returns the saved user's name, or null if there is no valid session.
  /// If the server cannot be reached, the saved session is kept.
  static Future<String?> restore() async {
    try {
      final saved = await _storage.read(key: 'token');
      if (saved == null) return null;
      final name = await _storage.read(key: 'name') ?? 'Bluewell user';
      try {
        final res = await http
            .get(
              Uri.parse('$base/me'),
              headers: {'Authorization': 'Bearer $saved'},
            )
            .timeout(const Duration(seconds: 5));
        if (res.statusCode == 401) {
          await _forget();
          return null;
        }
      } catch (_) {
        // Server unreachable: stay signed in.
      }
      if (token != null) return null; // someone logged in meanwhile
      token = saved;
      return name;
    } catch (_) {
      return null;
    }
  }

  static Future<void> _forget() async {
    try {
      await _storage.delete(key: 'token');
      await _storage.delete(key: 'name');
    } catch (_) {
      // Nothing more to do.
    }
  }

  /// Returns the user's name, or throws a message that can be shown.
  static Future<String> login(String email, String password) =>
      _auth('login', {'email': email, 'password': password});

  static Future<String> register(String name, String email, String password) =>
      _auth('register', {'name': name, 'email': email, 'password': password});

  static Future<String> _auth(String path, Map<String, String> body) async {
    final http.Response res;
    try {
      res = await http
          .post(
            Uri.parse('$base/auth/$path'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));
    } catch (_) {
      throw 'Cannot reach the server. Check that it is running.';
    }
    final Map<String, dynamic> data;
    try {
      data = jsonDecode(res.body) as Map<String, dynamic>;
    } catch (_) {
      throw 'The server sent an unexpected reply.';
    }
    if (res.statusCode >= 300) throw data['error'] ?? 'Request failed';
    token = data['token'] as String;
    final name = (data['user'] as Map<String, dynamic>)['name'] as String;
    try {
      await _storage.write(key: 'token', value: token);
      await _storage.write(key: 'name', value: name);
    } catch (_) {
      // Still signed in until the app closes.
    }
    return name;
  }

  static Future<void> logout() async {
    final old = token;
    if (old == null) return;
    token = null;
    await _forget();
    try {
      await http
          .post(
            Uri.parse('$base/auth/logout'),
            headers: {'Authorization': 'Bearer $old'},
          )
          .timeout(const Duration(seconds: 10));
    } catch (_) {
      // Already signed out on this device.
    }
  }
}
