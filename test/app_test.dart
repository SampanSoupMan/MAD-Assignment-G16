import 'package:bluewell/main.dart';
import 'package:bluewell/model/wellness_view_model.dart';
import 'package:bluewell/data/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

// Mock authentication service for automated testing.
class FakeAuthGateway implements BluewellAuthGateway {
  @override
  Future<Map<String, dynamic>> signInAndLoadProfile({
    required String email,
    required String password,
  }) async {
    if (email != 'demo@example.com' || password != 'demo1234') {
      throw StateError('Invalid test credentials');
    }

    return {'full_name': 'Alex Morgan'};
  }

  @override
  Future<void> signOut() async {}
}

void main() {
  testWidgets('authenticated login, tab navigation and reactive hydration', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final vm = WellnessViewModel(authService: FakeAuthGateway());

    addTearDown(vm.dispose);

    await tester.pumpWidget(BluewellApp(viewModel: vm));

    // Test empty email validation.
    await tester.pumpWidget(BluewellApp(viewModel: vm, enableMapTiles: false));

    await tester.ensureVisible(find.byKey(const Key('login-submit')));

    await tester.tap(find.byKey(const Key('login-submit')));

    await tester.pumpAndSettle();

    expect(find.text('Enter a valid email address'), findsOneWidget);

    // Enter test email.
    await tester.enterText(
      find.byKey(const Key('login-email')),
      'demo@example.com',
    );

    // Test incorrect password.
    await tester.enterText(
      find.byKey(const Key('login-password')),
      'incorrect123',
    );

    await tester.ensureVisible(find.byKey(const Key('login-submit')));

    await tester.tap(find.byKey(const Key('login-submit')));

    await tester.pumpAndSettle();

    expect(find.byKey(const Key('auth-error')), findsOneWidget);

    expect(vm.signedIn, isFalse);

    // Enter correct password.
    await tester.enterText(find.byKey(const Key('login-password')), 'demo1234');

    await tester.ensureVisible(find.byKey(const Key('login-submit')));

    await tester.tap(find.byKey(const Key('login-submit')));

    await tester.pumpAndSettle();

    expect(vm.signedIn, isTrue);

    // Continue to dashboard.
    await tester.ensureVisible(find.byKey(const Key('continue-today')));

    await tester.tap(find.byKey(const Key('continue-today')));

    await tester.pumpAndSettle();

    expect(find.text('Good morning, Alex'), findsOneWidget);

    // Test hydration.
    await tester.tap(find.byKey(const Key('tab-water')));

    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('water-250')));

    await tester.pumpAndSettle();

    expect(find.text('0.25 L'), findsOneWidget);

    await tester.tap(find.byKey(const Key('tab-today')));

    await tester.pumpAndSettle();

    expect(find.text('0.25 L'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('all design screens lay out at a narrow Android width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;

    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final vm = WellnessViewModel();

    addTearDown(vm.dispose);
    await tester.pumpWidget(BluewellApp(viewModel: vm));
    await tester.pumpWidget(BluewellApp(viewModel: vm, enableMapTiles: false));
    vm.demoSignIn();
    vm.setGender('Woman');

    for (final screen in AppScreen.values) {
      vm.go(screen);

      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull, reason: screen.name);
    }
  });
}
