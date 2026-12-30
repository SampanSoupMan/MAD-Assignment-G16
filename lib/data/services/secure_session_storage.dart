import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SecureSessionStorage extends LocalStorage {
  SecureSessionStorage({required this.sessionKey});

  final String sessionKey;

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  @override
  Future<void> initialize() async {}

  @override
  Future<bool> hasAccessToken() async {
    final session = await accessToken();
    return session != null && session.isNotEmpty;
  }

  @override
  Future<String?> accessToken() {
    return _storage.read(key: sessionKey);
  }

  @override
  Future<void> persistSession(String persistSessionString) {
    return _storage.write(key: sessionKey, value: persistSessionString);
  }

  @override
  Future<void> removePersistedSession() {
    return _storage.delete(key: sessionKey);
  }
}

class SecurePkceStorage extends GotrueAsyncStorage {
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  @override
  Future<String?> getItem({required String key}) {
    return _storage.read(key: key);
  }

  @override
  Future<void> setItem({required String key, required String value}) {
    return _storage.write(key: key, value: value);
  }

  @override
  Future<void> removeItem({required String key}) {
    return _storage.delete(key: key);
  }
}
