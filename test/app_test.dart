import 'dart:convert';

import 'package:bluewell/data/api.dart';
import 'package:bluewell/main.dart';
import 'package:bluewell/model/wellness_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Stands in for the backend, so tests need no running server.
final fakeServer = MockClient((request) async {
  final Object body = switch (request.url.path) {
    '/auth/login' => {
      'token': 'test-token',
      'user': {'name': 'Alex Morgan'},
    },
    '/me' => {'waterGoal': 2000, 'calorieGoal': 2000, 'stepGoal': 8000},
    '/water' when request.method == 'GET' => [
      {'amountMl': 1250, 'loggedAt': '2026-12-03T08:00:00'},
    ],
    '/meals' => [],
    _ => {},
  };
  return http.Response(jsonEncode(body), 200);
});

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));

  testWidgets('demo login, tab navigation and reactive hydration', (
    tester,
  ) async {
    addTearDown(() => Api.token = null);
    await http.runWithClient(() async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final vm = WellnessViewModel();
      addTearDown(vm.dispose);
      await tester.pumpWidget(BluewellApp(viewModel: vm, enableMapTiles: false));
      await tester.ensureVisible(find.byKey(const Key('login-submit')));
      await tester.tap(find.byKey(const Key('login-submit')));
      await tester.pumpAndSettle();
      expect(find.text('Enter a valid email address'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('login-email')),
        'demo@example.com',
      );
      await tester.enterText(find.byKey(const Key('login-password')), 'demo1234');
      await tester.ensureVisible(find.byKey(const Key('login-submit')));
      await tester.tap(find.byKey(const Key('login-submit')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('continue-today')));
      await tester.tap(find.byKey(const Key('continue-today')));
      await tester.pumpAndSettle();
      expect(find.text('Good morning, Alex'), findsOneWidget);
      await tester.tap(find.byKey(const Key('tab-water')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('water-250')));
      await tester.pumpAndSettle();
      expect(find.text('1.50 L'), findsOneWidget);
      await tester.tap(find.byKey(const Key('tab-today')));
      await tester.pumpAndSettle();
      expect(find.text('1.50 L'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }, () => fakeServer);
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
