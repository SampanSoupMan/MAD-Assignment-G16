import 'package:bluewell/data/services/auth_service.dart';
import 'package:bluewell/model/wellness_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

// Fake authentication and registration service.
class FakeRegistrationGateway
    implements BluewellAuthGateway, BluewellRegistrationGateway {
  String? registeredEmail;
  String? registeredName;

  int resendCount = 0;
  int saveCount = 0;

  Map<String, dynamic>? savedDetails;

  @override
  Future<void> requestRegistration({
    required String fullName,
    required String email,
    required String password,
  }) async {
    registeredEmail = email;
    registeredName = fullName;
  }

  @override
  Future<Map<String, dynamic>> confirmRegistration({
    required String email,
    required String code,
  }) async {
    if (email != registeredEmail || code != '123456') {
      throw StateError('Invalid verification code.');
    }

    return {'full_name': registeredName};
  }

  @override
  Future<void> resendRegistrationCode({required String email}) async {
    if (email != registeredEmail) {
      throw StateError('No pending registration.');
    }

    resendCount++;
  }

  @override
  Future<Map<String, dynamic>> saveRegistrationProfile(
    Map<String, dynamic> details,
  ) async {
    saveCount++;
    savedDetails = Map<String, dynamic>.from(details);

    return Map<String, dynamic>.from(details);
  }

  @override
  Future<Map<String, dynamic>> signInAndLoadProfile({
    required String email,
    required String password,
  }) async {
    throw UnimplementedError();
  }

  @override
  Future<void> signOut() async {}
}

void main() {
  late WellnessViewModel vm;
  late FakeRegistrationGateway gateway;

  setUp(() {
    gateway = FakeRegistrationGateway();

    vm = WellnessViewModel(authService: gateway);

    vm.go(AppScreen.register);
  });

  tearDown(() {
    vm.dispose();
  });

  Future<bool> registerUser() {
    return vm.registerAccount(
      fullName: 'Taylor Test',
      email: 'registration@example.com',
      password: 'TestPassword123',
    );
  }

  // Test 1: Registration request.
  test('registration requires email verification', () async {
    expect(await registerUser(), isTrue);

    expect(gateway.registeredEmail, 'registration@example.com');

    expect(vm.signedIn, isFalse);
    expect(vm.registrationVerified, isFalse);
    expect(vm.screen, AppScreen.register);
  });

  // Test 2: Invalid OTP.
  test('incorrect verification code is rejected', () async {
    await registerUser();

    final result = await vm.verifyRegistration('000000');

    expect(result, isFalse);
    expect(vm.signedIn, isFalse);
    expect(vm.registrationVerified, isFalse);
    expect(vm.authError, isNotNull);
  });

  // Test 3: Valid OTP.
  test('correct code opens personal details', () async {
    await registerUser();

    final result = await vm.verifyRegistration('123456');

    expect(result, isTrue);
    expect(vm.signedIn, isTrue);
    expect(vm.registrationVerified, isTrue);
    expect(vm.screen, AppScreen.personal);
    expect(vm.profile.name, 'Taylor Test');
    expect(vm.waterMl, 0);
  });

  // Test 4: Resend OTP.
  test('verification code can be resent', () async {
    await registerUser();

    final result = await vm.resendRegistrationCode();

    expect(result, isTrue);
    expect(gateway.resendCount, 1);
  });

  // Test 5: Save personal details.
  test('personal details are submitted successfully', () async {
    await registerUser();
    await vm.verifyRegistration('123456');

    await vm.finishRegistration(
      const HealthProfile(
        name: 'Taylor Test',
        height: 170,
        weight: 65,
        gender: 'Prefer not to say',
      ),
    );

    expect(vm.screen, AppScreen.welcome);
    expect(vm.profile.name, 'Taylor Test');
    expect(vm.profile.height, 170);
    expect(vm.profile.weight, 65);
    expect(gateway.saveCount, 1);
    expect(gateway.savedDetails?['height_cm'], 170);
  });

  // Test 6: Skip optional details.
  test('personal details can be skipped', () async {
    await registerUser();
    await vm.verifyRegistration('123456');

    vm.skipRegistrationDetails();

    expect(vm.screen, AppScreen.welcome);
    expect(vm.signedIn, isTrue);
    expect(gateway.saveCount, 0);
  });
}
