import 'dart:convert';
import 'package:http/http.dart' as http;

/// Talks to the Bluewell backend. 10.0.2.2 is your computer, seen from the
/// Android emulator.
class Api {
  static const base = String.fromEnvironment(
    'API_URL',
    defaultValue: 'http://10.0.2.2:3000',
  );
  static String? token; // in memory only for now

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
    return (data['user'] as Map<String, dynamic>)['name'] as String;
  }

  static Future<void> logout() async {
    final old = token;
    if (old == null) return;
    token = null;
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
