import 'package:bluewell/main.dart';
import 'package:bluewell/model/wellness_view_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('demo login, tab navigation and reactive hydration', (
    tester,
  ) async {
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
