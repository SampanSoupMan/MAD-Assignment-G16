import 'dart:math' as math;
import 'package:flutter/foundation.dart';

// The Figma reference depicts Thursday, 3 December 2026. All demo data is
// intentionally tied to that date, not to a user's real health history.
final demoDate = DateTime(2026, 12, 3);

enum AppScreen {
  login,
  register,
  personal,
  welcome,
  today,
  water,
  meals,
  progress,
  profile,
  activity,
  logMeal,
  nearby,
  reminders,
  gender,
  cycle,
  logPeriod,
  sync,
}

enum TrendMetric { water, calories, heart }

const mainTabs = [
  AppScreen.today,
  AppScreen.water,
  AppScreen.meals,
  AppScreen.progress,
  AppScreen.profile,
];
const genderOptions = ['Not specified', 'Woman', 'Man', 'Prefer not to say'];
const activityOptions = [
  'Not specified',
  'Sedentary',
  'Lightly active',
  'Moderately active',
  'Very active',
];
const wellnessOptions = [
  'Not specified',
  'Build healthy habits',
  'Stay active',
  'Manage weight',
  'Improve hydration',
];

class WaterEntry {
  const WaterEntry(this.ml, this.time);
  final int ml;
  final String time;
}

class MealEntry {
  const MealEntry({
    required this.name,
    required this.type,
    required this.calories,
    required this.time,
    this.notes = '',
    this.demoPhoto = '',
  });
  final String name, type, time, notes, demoPhoto;
  final int calories;
}

class HealthProfile {
  const HealthProfile({
    this.name = 'Alex Morgan',
    this.birthDate,
    this.height = 172,
    this.weight = 68,
    this.gender = 'Not specified',
    this.activity = 'Moderately active',
    this.goal = 'Build healthy habits',
    this.notes = '',
  });
  final String name, gender, activity, goal, notes;
  final DateTime? birthDate;
  final double? height, weight;
  int? get age {
    final b = birthDate;
    if (b == null) return null;
    return demoDate.year -
        b.year -
        ((demoDate.month < b.month ||
                (demoDate.month == b.month && demoDate.day < b.day))
            ? 1
            : 0);
  }

  HealthProfile withGender(String value) => HealthProfile(
    name: name,
    birthDate: birthDate,
    height: height,
    weight: weight,
    gender: value,
    activity: activity,
    goal: goal,
    notes: notes,
  );
}

class NearbyPlace {
  const NearbyPlace(
    this.name,
    this.category,
    this.detail,
    this.distance,
    this.x,
    this.y,
  );
  final String name, category, detail;
  final double distance, x, y;
}

const samplePlaces = [
  NearbyPlace(
    'Willow Park',
    'Parks',
    'Walking trails · Open until 8 PM',
    .4,
    .23,
    .21,
  ),
  NearbyPlace(
    'Campus Fitness Centre',
    'Gyms',
    'Gym · Open until 10 PM',
    .8,
    .67,
    .43,
  ),
  NearbyPlace(
    'Riverside Health Clinic',
    'Clinics',
    'Clinic · Open until 6 PM',
    1.3,
    .84,
    .72,
  ),
];

// UI state and demo commands. Backend teammates should keep these typed models
// and replace in-memory commands with repository/API implementations (see handover).
class WellnessViewModel extends ChangeNotifier {
  WellnessViewModel() {
    _resetData();
  }
  AppScreen screen = AppScreen.login;
  AppScreen currentTab = AppScreen.today;
  final List<AppScreen> _history = [];
  late HealthProfile profile;
  final List<WaterEntry> _water = [];
  final List<MealEntry> _meals = [];
  List<WaterEntry> get waterEntries => List.unmodifiable(_water);
  List<MealEntry> get meals => List.unmodifiable(_meals);
  int waterGoal = 2000, calorieGoal = 2000, stepGoal = 8000;
  final int steps = 6420, heartRate = 72;
  final double distanceKm = 4.7;
  bool offline = false, signedIn = false;
  int pendingChanges = 0;
  String syncTime = '9:41 AM';
  final List<bool> reminders = [true, true, false];
  String quietHours = '10:00 PM to 7:00 AM';
  String registrationName = '';
  DateTime periodStart = DateTime(2026, 11, 12);
  String periodFlow = 'Light', periodSymptoms = 'None selected';
  bool periodLogged = false;
  bool demoWatch = true;
  bool get canBack => _history.isNotEmpty;
  bool get showCycle => profile.gender == 'Woman';
  int get activeReminders => reminders.where((x) => x).length;
  int get waterMl => _water.fold(0, (sum, e) => sum + e.ml);
  int get calories => _meals.fold(0, (sum, e) => sum + e.calories);
  int get waterRemaining => math.max(0, waterGoal - waterMl);
  int get caloriesRemaining => math.max(0, calorieGoal - calories);
  DateTime get nextPeriod => periodStart.add(const Duration(days: 28));
  String get firstName => profile.name.trim().split(RegExp(r'\s+')).first;
  String get syncLabel => offline
      ? 'Offline demo · $pendingChanges pending'
      : 'Demo up to date · $syncTime';

  void _resetData() {
    profile = HealthProfile(birthDate: DateTime(2004, 6, 18));
    _water
      ..clear()
      ..addAll(const [
        WaterEntry(500, '12:10 PM'),
        WaterEntry(250, '10:20 AM'),
        WaterEntry(500, '8:05 AM'),
      ]);
    _meals
      ..clear()
      ..addAll(const [
        MealEntry(
          name: 'Greek yogurt & granola',
          type: 'Breakfast',
          calories: 420,
          time: '8:30 AM',
        ),
        MealEntry(
          name: 'Chicken grain bowl',
          type: 'Lunch',
          calories: 650,
          time: '12:30 PM',
        ),
        MealEntry(
          name: 'Trail mix & latte',
          type: 'Snack',
          calories: 350,
          time: '1:45 PM',
        ),
      ]);
    waterGoal = 2000;
    calorieGoal = 2000;
    stepGoal = 8000;
    offline = false;
    pendingChanges = 0;
    syncTime = '9:41 AM';
    reminders.setAll(0, [true, true, false]);
    quietHours = '10:00 PM to 7:00 AM';
    periodStart = DateTime(2026, 11, 12);
    periodFlow = 'Light';
    periodSymptoms = 'None selected';
    periodLogged = false;
    demoWatch = true;
    registrationName = '';
  }

  void go(AppScreen page) {
    screen = page;
    if (mainTabs.contains(page)) currentTab = page;
    notifyListeners();
  }

  void open(AppScreen page) {
    if (screen == page) return;
    _history.add(screen);
    go(page);
  }

  void back() {
    if (_history.isNotEmpty)
      go(_history.removeLast());
    else if (signedIn)
      selectTab(AppScreen.today);
    else
      go(AppScreen.login);
  }

  void selectTab(AppScreen tab) {
    if (!mainTabs.contains(tab)) throw ArgumentError('Not a main tab');
    _history.clear();
    currentTab = tab;
    go(tab);
  }

  void demoSignIn() {
    // No credentials are stored or sent. Real authentication belongs to backend.
    _resetData();
    signedIn = true;
    _history.clear();
    currentTab = AppScreen.today;
    go(AppScreen.welcome);
  }

  /// Opens Today for a session saved on this phone.
  void restoreSession(String name) {
    _resetData();
    _water.clear();
    _meals.clear();
    profile = HealthProfile(name: name, birthDate: profile.birthDate);
    signedIn = true;
    _history.clear();
    currentTab = AppScreen.today;
    go(AppScreen.today);
  }

  void startRegistration(String name) {
    if (name.trim().isEmpty) throw ArgumentError('Name required');
    registrationName = name.trim();
    open(AppScreen.personal);
  }

  void finishRegistration(HealthProfile details) {
    _resetData();
    profile = details;
    signedIn = true;
    _history.clear();
    currentTab = AppScreen.today;
    go(AppScreen.welcome);
  }

  void logout() {
    _resetData();
    signedIn = false;
    _history.clear();
    currentTab = AppScreen.today;
    go(AppScreen.login);
  }

  void _changed() {
    if (offline)
      pendingChanges++;
    else
      syncTime = 'demo updated';
    notifyListeners();
  }

  void addWater(int ml) {
    if (ml <= 0 || ml > 10000) throw ArgumentError('Enter 1–10000 mL');
    _water.insert(0, WaterEntry(ml, 'Just added'));
    onWaterAdded?.call(_water.first);
    _changed();
  }

  void setGoals({
    required int water,
    required int calories,
    required int steps,
  }) {
    if (water <= 0 ||
        calories <= 0 ||
        steps <= 0 ||
        water > 100000 ||
        calories > 100000 ||
        steps > 1000000)
      throw ArgumentError('Enter positive goals within demo limits');
    waterGoal = water;
    calorieGoal = calories;
    stepGoal = steps;
    onGoalsChanged?.call();
    _changed();
  }

  void addMeal(MealEntry meal) {
    if (meal.name.trim().isEmpty || meal.calories < 0 || meal.calories > 100000)
      throw ArgumentError('Invalid meal');
    _meals.add(meal);
    onMealAdded?.call(meal);
    _changed();
  }

  void updateProfile(HealthProfile value) {
    profile = value;
    _changed();
  }

  void setGender(String value) {
    if (!genderOptions.contains(value)) throw ArgumentError('Invalid choice');
    updateProfile(profile.withGender(value));
  }

  void toggleReminder(int index, bool value) {
    reminders[index] = value;
    _changed();
  }

  void setQuietHours(String value) {
    quietHours = value;
    _changed();
  }

  void toggleWatch() {
    demoWatch = !demoWatch;
    notifyListeners();
  }

  void toggleOffline() {
    offline = !offline;
    if (!offline) {
      pendingChanges = 0;
      syncTime = 'demo reconnected';
    }
    notifyListeners();
  }

  void refresh() {
    if (!offline) syncTime = 'demo refreshed';
    notifyListeners();
  }

  void logPeriod(DateTime date, String flow, String symptoms) {
    if (!showCycle || date.isAfter(demoDate))
      throw ArgumentError('Cycle unavailable or future date');
    periodStart = date;
    periodFlow = flow;
    periodSymptoms = symptoms;
    periodLogged = true;
    _changed();
  }

  // Historical values are fictional; today is derived from the same shared model.
  List<double> series(TrendMetric metric, bool month) {
    final week = switch (metric) {
      TrendMetric.water => [1.8, 2.2, 2.0, waterMl / 1000],
      TrendMetric.calories => [1900.0, 1820.0, 1980.0, calories.toDouble()],
      TrendMetric.heart => [70.0, 72.0, 70.0, heartRate.toDouble()],
    };
    if (!month) return week;
    final history = switch (metric) {
      TrendMetric.water => [1.6, 1.8, 1.7],
      TrendMetric.calories => [1820.0, 1790.0, 1850.0],
      TrendMetric.heart => [72.0, 71.0, 70.0],
    };
    return [...history, week.reduce((a, b) => a + b) / week.length];
  }

  double average(TrendMetric metric, bool month) {
    final values = series(metric, month);
    return values.reduce((a, b) => a + b) / values.length;
  }
  void Function(WaterEntry)? onWaterAdded;
  void Function(MealEntry)? onMealAdded;
  void Function()? onGoalsChanged;

  void loadToday({
    required List<WaterEntry> water,
    required List<MealEntry> meals,
    required List<int> goals,
  }) {
    _water..clear()..addAll(water);
    _meals..clear()..addAll(meals);
    waterGoal = goals[0];
    calorieGoal = goals[1];
    stepGoal = goals[2];
    notifyListeners();
  }
}
