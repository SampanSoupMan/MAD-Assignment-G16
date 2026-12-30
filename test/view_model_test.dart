import 'package:bluewell/model/wellness_view_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late WellnessViewModel vm;
  setUp(() => vm = WellnessViewModel());
  tearDown(() => vm.dispose());

  test('water entry updates daily intake and progress', () {
    vm.addWater(250);
    expect(vm.waterMl, 1500);
    expect(vm.waterEntries.first.ml, 250);
    expect(vm.series(TrendMetric.water, false).last, 1.5);
  });
  test('water rejects zero and negative amounts', () {
    expect(() => vm.addWater(0), throwsArgumentError);
    expect(() => vm.addWater(-10), throwsArgumentError);
    expect(vm.waterMl, 1250);
  });
  test(
    'goal changes affect remaining intake and never show a negative balance',
    () {
      vm.setGoals(water: 1000, calories: 1000, steps: 6000);
      expect(vm.waterRemaining, 0);
      expect(vm.caloriesRemaining, 0);
    },
  );
  test('invalid goals leave existing goals intact', () {
    expect(
      () => vm.setGoals(water: 0, calories: 2000, steps: 8000),
      throwsArgumentError,
    );
    expect(vm.waterGoal, 2000);
  });
  test('meal logging updates calorie snapshot and history', () {
    vm.addMeal(
      MealEntry(
        name: 'Rice bowl',
        type: 'Dinner',
        calories: 580,
        time: '6:00 PM',
      ),
    );
    expect(vm.calories, 2000);
    expect(vm.meals.last.name, 'Rice bowl');
    expect(vm.series(TrendMetric.calories, false).last, 2000);
  });
  test('offline entries queue until simulated reconnect', () {
    vm.toggleOffline();
    vm.addWater(250);
    vm.addMeal(
      MealEntry(name: 'Snack', type: 'Snack', calories: 100, time: '4:00 PM'),
    );
    expect(vm.pendingChanges, 2);
    vm.refresh();
    expect(vm.pendingChanges, 2);
    vm.toggleOffline();
    expect(vm.pendingChanges, 0);
    expect(vm.waterMl, 1500);
    expect(vm.calories, 1520);
  });
  test('reminder toggles and cycle visibility follow preferences', () {
    expect(vm.activeReminders, 2);
    vm.toggleReminder(2, true);
    expect(vm.activeReminders, 3);
    expect(vm.showCycle, false);
    vm.setGender('Woman');
    expect(vm.showCycle, true);
    vm.setGender('Prefer not to say');
    expect(vm.showCycle, false);
  });
  test('cycle estimation follows the saved start and is sample-only', () {
    vm.setGender('Woman');
    vm.logPeriod(demoDate, 'Light', 'None selected');
    expect(vm.nextPeriod, DateTime(2026, 12, 31));
    expect(vm.periodStart, demoDate);
  });
  test('tab and secondary navigation preserve the correct return page', () {
    vm.demoSignIn();
    vm.selectTab(AppScreen.today);
    vm.open(AppScreen.nearby);
    expect(vm.screen, AppScreen.nearby);
    expect(vm.currentTab, AppScreen.today);
    vm.back();
    expect(vm.screen, AppScreen.today);
    vm.selectTab(AppScreen.profile);
    vm.open(AppScreen.gender);
    vm.back();
    expect(vm.screen, AppScreen.profile);
  });
  test('logout resets demo session and discards private entries', () async {
    vm.demoSignIn();
    vm.addWater(500);
    vm.setGender('Woman');
    vm.toggleOffline();

    await vm.logout();

    expect(vm.screen, AppScreen.login);
    expect(vm.waterMl, 1250);
    expect(vm.showCycle, false);
    expect(vm.offline, false);
    expect(vm.pendingChanges, 0);
  });
}
