import 'package:supabase_flutter/supabase_flutter.dart';

// Login and logout interface
abstract interface class BluewellAuthGateway {
  Future<Map<String, dynamic>> signInAndLoadProfile({
    required String email,
    required String password,
  });

  Future<void> signOut();
}

// Registration interface
abstract interface class BluewellRegistrationGateway {
  Future<void> requestRegistration({
    required String fullName,
    required String email,
    required String password,
  });

  Future<Map<String, dynamic>> confirmRegistration({
    required String email,
    required String code,
  });

  Future<void> resendRegistrationCode({required String email});

  Future<Map<String, dynamic>> saveRegistrationProfile(
    Map<String, dynamic> details,
  );
}

abstract class BluewellPasswordRecoveryGateway {
  Future<void> requestPasswordReset({required String email});

  Future<void> resetPasswordWithCode({
    required String email,
    required String code,
    required String newPassword,
  });
}

class AuthService
    implements
        BluewellAuthGateway,
        BluewellRegistrationGateway,
        BluewellPasswordRecoveryGateway {
  AuthService({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  User? get currentUser => _client.auth.currentUser;

  Session? get currentSession => _client.auth.currentSession;

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  // Login
  Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) {
    return _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  // Create a new account
  Future<AuthResponse> signUp({
    required String fullName,
    required String email,
    required String password,
  }) {
    return _client.auth.signUp(
      email: email.trim(),
      password: password,
      data: {'full_name': fullName.trim()},
    );
  }

  // Retrieve a user profile
  Future<Map<String, dynamic>> _loadProfile(String userId) async {
    return await _client.from('profiles').select().eq('id', userId).single();
  }

  // Login and retrieve profile
  @override
  Future<Map<String, dynamic>> signInAndLoadProfile({
    required String email,
    required String password,
  }) async {
    if (currentSession != null) {
      await signOut();
    }

    final response = await signIn(email: email, password: password);

    final user = response.user;

    if (user == null || response.session == null) {
      throw StateError('No authenticated session.');
    }

    try {
      return await _loadProfile(user.id);
    } catch (_) {
      await signOut();
      rethrow;
    }
  }

  // Start registration and send verification code
  @override
  Future<void> requestRegistration({
    required String fullName,
    required String email,
    required String password,
  }) async {
    if (currentSession != null) {
      await signOut();
    }

    final response = await signUp(
      fullName: fullName,
      email: email,
      password: password,
    );

    if (response.session != null) {
      await signOut();

      throw StateError('Email confirmation must be enabled.');
    }

    if (response.user == null) {
      throw StateError('Registration could not be completed.');
    }
  }

  // Verify the email OTP
  @override
  Future<Map<String, dynamic>> confirmRegistration({
    required String email,
    required String code,
  }) async {
    final response = await _client.auth.verifyOTP(
      email: email.trim(),
      token: code.trim(),
      type: OtpType.email,
    );

    final user = response.user;

    if (user == null || response.session == null) {
      throw StateError('Email verification failed.');
    }

    try {
      return await _loadProfile(user.id);
    } catch (_) {
      await signOut();
      rethrow;
    }
  }

  // Resend the verification code
  @override
  Future<void> resendRegistrationCode({required String email}) async {
    await _client.auth.resend(type: OtpType.signup, email: email.trim());
  }

  // Save personal details to PostgreSQL
  @override
  Future<Map<String, dynamic>> saveRegistrationProfile(
    Map<String, dynamic> details,
  ) async {
    final user = currentUser;

    if (user == null || currentSession == null) {
      throw StateError('User is not authenticated.');
    }

    return await _client
        .from('profiles')
        .update(details)
        .eq('id', user.id)
        .select()
        .single();
  }

  // Request password reset verification code
  @override
  Future<void> requestPasswordReset({required String email}) async {
    await _client.auth.resetPasswordForEmail(email.trim());
  }

  // Verify recovery OTP and update password
  @override
  Future<void> resetPasswordWithCode({
    required String email,
    required String code,
    required String newPassword,
  }) async {
    if (!RegExp(r'^\d{6}$').hasMatch(code.trim())) {
      throw AuthException('Enter a valid six-digit verification code.');
    }

    if (newPassword.length < 8) {
      throw AuthException('Password must contain at least 8 characters.');
    }

    if (currentSession != null) {
      throw AuthException('Sign out before resetting your password.');
    }

    try {
      final response = await _client.auth.verifyOTP(
        email: email.trim(),
        token: code.trim(),
        type: OtpType.recovery,
      );

      if (response.session == null) {
        throw AuthException('Password recovery verification failed.');
      }

      await _client.auth.updateUser(UserAttributes(password: newPassword));
    } finally {
      await signOut();
    }
  }

  // Logout
  @override
  Future<void> signOut() async {
    if (_client.auth.currentSession != null) {
      await _client.auth.signOut(scope: SignOutScope.local);
    }
  }
}
