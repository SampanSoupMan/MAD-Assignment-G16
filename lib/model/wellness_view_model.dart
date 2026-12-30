import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import '../data/services/auth_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException;
import '../data/services/dashboard_service.dart';
import 'dart:async';
import '../data/models/dashboard_snapshot.dart';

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
  const WaterEntry(this.ml, this.time, {this.id, this.loggedAt});

  final int ml;
  final String time;
  final String? id;
  final DateTime? loggedAt;
}

class MealEntry {
  const MealEntry({
    required this.name,
    required this.type,
    required this.calories,
    required this.time,
    this.notes = '',
    this.demoPhoto = '',
    this.id,
    this.loggedAt,
    this.photoPath,
  });

  final String name, type, time, notes, demoPhoto;
  final int calories;

  final String? id;
  final DateTime? loggedAt;
  final String? photoPath;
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
  WellnessViewModel({
    BluewellAuthGateway? authService,
    BluewellDashboardGateway? dashboardService,
  }) : _authService = authService,
       _dashboardService = dashboardService {
    _resetData();
  }

  final BluewellAuthGateway? _authService;
  final BluewellDashboardGateway? _dashboardService;

  bool dashboardBusy = false;
  String? dashboardError;
  DateTime? dashboardDate;

  bool hasStepsData = false;
  bool hasDistanceData = false;
  bool hasHeartRateData = false;

  int _dashboardRequestId = 0;

  bool get hasDashboardService => _dashboardService != null;

  DateTime get dashboardDisplayDate =>
      hasDashboardService ? dashboardDate ?? DateTime.now() : demoDate;

  bool historyBusy = false;
  String? historyError;

  int _historyRequestId = 0;

  List<DashboardHistoryDay> _trendDays = [];

  bool get historyLoaded => _trendDays.isNotEmpty;

  bool goalsBusy = false;
  String? goalsError;

  int _goalsRequestId = 0;

  bool authBusy = false;
  String? authError;

  String? registrationEmail;
  bool registrationVerified = false;

  String? _recoveryError;

  bool get recoveryBusy => authBusy;
  String? get recoveryError => _recoveryError;

  AppScreen screen = AppScreen.login;
  AppScreen currentTab = AppScreen.today;
  final List<AppScreen> _history = [];
  late HealthProfile profile;
  final List<WaterEntry> _water = [];
  final List<MealEntry> _meals = [];
  List<WaterEntry> get waterEntries => List.unmodifiable(_water);
  List<MealEntry> get meals => List.unmodifiable(_meals);
  int waterGoal = 2000, calorieGoal = 2000, stepGoal = 8000;
  int steps = 6420;
  int heartRate = 72;
  double distanceKm = 4.7;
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
    _goalsRequestId++;

    goalsBusy = false;
    goalsError = null;

    _historyRequestId++;

    historyBusy = false;
    historyError = null;
    _trendDays.clear();

    _dashboardRequestId++;

    dashboardBusy = false;
    dashboardError = null;
    dashboardDate = null;

    steps = hasDashboardService ? 0 : 6420;
    heartRate = hasDashboardService ? 0 : 72;
    distanceKm = hasDashboardService ? 0.0 : 4.7;

    hasStepsData = !hasDashboardService;
    hasDistanceData = !hasDashboardService;
    hasHeartRateData = !hasDashboardService;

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
    registrationEmail = null;
    registrationVerified = false;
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
    if (authBusy) return;

    if (screen == AppScreen.personal && registrationVerified) {
      skipRegistrationDetails();
      return;
    }

    if (_history.isNotEmpty)
      go(_history.removeLast());
    else if (signedIn)
      selectTab(AppScreen.today);
    else
      go(AppScreen.login);
  }

  void selectTab(AppScreen tab) {
    if (!mainTabs.contains(tab)) {
      throw ArgumentError('Not a main tab');
    }

    debugPrint(
      'Tab selected: $tab, '
      'dashboardService=$hasDashboardService, '
      'signedIn=$signedIn',
    );

    _history.clear();
    currentTab = tab;
    go(tab);

    if (hasDashboardService &&
        signedIn &&
        (tab == AppScreen.today || dashboardDate == null)) {
      unawaited(loadDashboard());
    }

    // Load historical records when opening Progress.
    if (hasDashboardService && signedIn && tab == AppScreen.progress) {
      unawaited(loadHistory());
    }
  }

  Future<void> login({required String email, required String password}) async {
    if (authBusy) return;

    authBusy = true;
    authError = null;
    notifyListeners();

    try {
      final service = _authService;

      if (service == null) {
        throw StateError('Authentication service unavailable.');
      }

      final data = await service.signInAndLoadProfile(
        email: email,
        password: password,
      );

      _resetData();

      profile = HealthProfile(
        name: data['full_name']?.toString() ?? 'Bluewell user',
        birthDate: DateTime.tryParse(data['birth_date']?.toString() ?? ''),
        height: double.tryParse(data['height_cm']?.toString() ?? ''),
        weight: double.tryParse(data['weight_kg']?.toString() ?? ''),
        gender: data['gender_preference']?.toString() ?? 'Not specified',
        activity: data['activity_level']?.toString() ?? 'Not specified',
        goal: data['wellness_goal']?.toString() ?? 'Not specified',
        notes: data['health_notes']?.toString() ?? '',
      );

      _water.clear();
      _meals.clear();
      demoWatch = false;

      signedIn = true;
      _history.clear();
      currentTab = AppScreen.today;
      screen = AppScreen.welcome;
    } catch (_) {
      signedIn = false;
      authError = 'Unable to sign in. Check your credentials and connection.';
    } finally {
      authBusy = false;
      notifyListeners();
    }
  }

  void demoSignIn() {
    // No credentials are stored or sent. Real authentication belongs to backend.
    _resetData();
    signedIn = true;
    _history.clear();
    currentTab = AppScreen.today;
    go(AppScreen.welcome);
  }

  // Convert database records into the existing HealthProfile model.
  HealthProfile _profileFromData(Map<String, dynamic> data) {
    return HealthProfile(
      name: data['full_name']?.toString() ?? 'Bluewell user',
      birthDate: DateTime.tryParse(data['birth_date']?.toString() ?? ''),
      height: double.tryParse(data['height_cm']?.toString() ?? ''),
      weight: double.tryParse(data['weight_kg']?.toString() ?? ''),
      gender: data['gender_preference']?.toString() ?? 'Not specified',
      activity: data['activity_level']?.toString() ?? 'Not specified',
      goal: data['wellness_goal']?.toString() ?? 'Not specified',
      notes: data['health_notes']?.toString() ?? '',
    );
  }

  // Shared loading and error handling for registration.
  Future<bool> _runRegistrationAction(
    Future<void> Function(BluewellRegistrationGateway) action,
    String failureMessage,
  ) async {
    if (authBusy) return false;

    authBusy = true;
    authError = null;
    notifyListeners();

    try {
      final service = _authService;

      if (service is! BluewellRegistrationGateway) {
        throw StateError('Registration service unavailable.');
      }

      await action(service as BluewellRegistrationGateway);

      return true;
    } catch (error) {
      if (kDebugMode) {
        if (error is AuthException) {
          debugPrint('Registration error: ${error.message}');
          debugPrint('Error code: ${error.code}');
          debugPrint('Status code: ${error.statusCode}');
        } else if (error is StateError) {
          debugPrint('Registration error: ${error.message}');
        } else {
          debugPrint('Registration error type: ${error.runtimeType}');
        }
      }

      authError = failureMessage;
      return false;
    } finally {
      authBusy = false;
      notifyListeners();
    }
  }

  // Create account and request verification code.
  Future<bool> registerAccount({
    required String fullName,
    required String email,
    required String password,
  }) {
    return _runRegistrationAction((service) async {
      registrationEmail = null;
      registrationName = '';

      await service.requestRegistration(
        fullName: fullName,
        email: email,
        password: password,
      );

      registrationName = fullName.trim();
      registrationEmail = email.trim();
    }, 'Registration failed. Check your details and connection.');
  }

  // Verify the email OTP.
  Future<bool> verifyRegistration(String code) {
    return _runRegistrationAction((service) async {
      final email = registrationEmail;

      if (email == null) {
        throw StateError('No pending registration.');
      }

      final data = await service.confirmRegistration(email: email, code: code);

      _resetData();

      profile = _profileFromData(data);
      registrationName = profile.name;

      _water.clear();
      _meals.clear();
      demoWatch = false;

      registrationVerified = true;
      signedIn = true;

      _history.clear();
      currentTab = AppScreen.today;
      screen = AppScreen.personal;
    }, 'Verification failed. The code may be invalid or expired.');
  }

  // Resend email verification code.
  Future<bool> resendRegistrationCode() {
    return _runRegistrationAction((service) async {
      final email = registrationEmail;

      if (email == null) {
        throw StateError('No pending registration.');
      }

      await service.resendRegistrationCode(email: email);
    }, 'Unable to resend the code. Please wait before trying again.');
  }

  // Save optional personal details.
  Future<void> finishRegistration(HealthProfile details) async {
    if (!registrationVerified || !signedIn) {
      authError = 'Please verify your email first.';
      notifyListeners();
      return;
    }

    await _runRegistrationAction((service) async {
      final data = await service.saveRegistrationProfile({
        'full_name': details.name.trim(),
        'birth_date': details.birthDate?.toIso8601String().split('T').first,
        'height_cm': details.height,
        'weight_kg': details.weight,
        'gender_preference': details.gender,
        'activity_level': details.activity,
        'wellness_goal': details.goal,
        'health_notes': details.notes,
      });

      profile = _profileFromData(data);

      _completeRegistration();
    }, 'Unable to save personal details. Please try again.');
  }

  // Continue without saving optional personal details.
  void skipRegistrationDetails() {
    if (authBusy || !registrationVerified || !signedIn) {
      return;
    }

    _completeRegistration();
    notifyListeners();
  }

  // Navigate to the welcome screen.
  void _completeRegistration() {
    registrationVerified = false;
    registrationEmail = null;
    registrationName = '';
    authError = null;

    _history.clear();
    currentTab = AppScreen.today;
    screen = AppScreen.welcome;
  }

  // Shared loading and error handling for password recovery.
  Future<bool> _runPasswordRecoveryAction(
    Future<void> Function(BluewellPasswordRecoveryGateway) action,
    String failureMessage,
  ) async {
    if (authBusy) return false;

    if (signedIn) {
      _recoveryError = 'Please sign out before resetting your password.';
      notifyListeners();
      return false;
    }

    authBusy = true;
    _recoveryError = null;
    notifyListeners();

    try {
      final service = _authService;

      if (service is! BluewellPasswordRecoveryGateway) {
        throw StateError('Password recovery service unavailable.');
      }

      await action(service as BluewellPasswordRecoveryGateway);

      return true;
    } catch (_) {
      _recoveryError = failureMessage;
      return false;
    } finally {
      authBusy = false;
      notifyListeners();
    }
  }

  // Request password reset verification code.
  Future<bool> requestPasswordReset({required String email}) {
    return _runPasswordRecoveryAction((service) async {
      await service.requestPasswordReset(email: email.trim());
    }, 'Unable to request a verification code. Please try again.');
  }

  // Verify recovery code and update password.
  Future<bool> resetPasswordWithCode({
    required String email,
    required String code,
    required String newPassword,
  }) {
    return _runPasswordRecoveryAction(
      (service) async {
        await service.resetPasswordWithCode(
          email: email.trim(),
          code: code.trim(),
          newPassword: newPassword,
        );
      },
      'Unable to confirm the password reset. '
      'Check your details or request a new code.',
    );
  }

  // Clear previous password recovery errors.
  void clearRecoveryError() {
    if (authBusy) return;

    _recoveryError = null;
    notifyListeners();
  }

  Future<void> logout() async {
    if (authBusy) return;

    authBusy = true;
    authError = null;
    notifyListeners();

    String? signOutError;

    try {
      await _authService?.signOut();
    } catch (_) {
      signOutError = 'Server sign-out could not be confirmed.';
    } finally {
      _resetData();
      signedIn = false;
      _history.clear();
      currentTab = AppScreen.today;
      screen = AppScreen.login;
      authError = signOutError;
      authBusy = false;
      notifyListeners();
    }
  }

  String _formatLogTime(DateTime dateTime) {
    final local = dateTime.toLocal();

    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;

    final minute = local.minute.toString().padLeft(2, '0');
    final period = local.hour < 12 ? 'AM' : 'PM';

    return '$hour:$minute $period';
  }

  Future<void> loadDashboard({DateTime? date}) async {
    final service = _dashboardService;

    if (kDebugMode) {
      debugPrint(
        'Dashboard request: '
        'service=${service != null}, '
        'signedIn=$signedIn, '
        'busy=$dashboardBusy',
      );
    }

    if (service == null || !signedIn || dashboardBusy || goalsBusy) {
      return;
    }

    final requestId = ++_dashboardRequestId;

    dashboardBusy = true;
    dashboardError = null;
    notifyListeners();

    try {
      final data = await service.loadDashboard(date: date ?? DateTime.now());

      if (kDebugMode) {
        debugPrint(
          'Dashboard loaded: '
          '${data.waterLogs.length} water records, '
          '${data.mealLogs.length} meal records',
        );
      }

      if (!signedIn || requestId != _dashboardRequestId) {
        return;
      }

      dashboardDate = data.date;

      // Daily goals.
      waterGoal = data.waterGoalMl ?? waterGoal;
      calorieGoal = data.calorieGoalKcal ?? calorieGoal;
      stepGoal = data.stepGoal ?? stepGoal;

      // Activity data.
      steps = data.steps ?? 0;
      distanceKm = data.distanceKm ?? 0.0;
      heartRate = data.averageHeartRateBpm ?? 0;

      hasStepsData = data.steps != null;
      hasDistanceData = data.distanceKm != null;
      hasHeartRateData = data.averageHeartRateBpm != null;

      // Water records.
      _water
        ..clear()
        ..addAll(
          data.waterLogs.map(
            (log) => WaterEntry(
              log.amountMl,
              _formatLogTime(log.loggedAt),
              id: log.id,
              loggedAt: log.loggedAt,
            ),
          ),
        );

      // Meal records.
      _meals
        ..clear()
        ..addAll(
          data.mealLogs.map(
            (log) => MealEntry(
              name: log.name,
              type: log.type,
              calories: log.calories,
              time: _formatLogTime(log.loggedAt),
              notes: log.notes,
              id: log.id,
              loggedAt: log.loggedAt,
              photoPath: log.photoPath,
            ),
          ),
        );
    } catch (error) {
      if (kDebugMode) {
        debugPrint('Dashboard error: $error');
      }

      if (requestId == _dashboardRequestId) {
        dashboardError = 'Unable to load dashboard. Please try again.';
      }
    } finally {
      if (requestId == _dashboardRequestId) {
        dashboardBusy = false;
        notifyListeners();
      }
    }
  }

  Future<void> loadHistory() async {
    if (!signedIn || historyBusy) return;

    final service = _dashboardService;

    if (service is! BluewellDashboardHistoryGateway) {
      return;
    }

    final requestId = ++_historyRequestId;

    historyBusy = true;
    historyError = null;
    notifyListeners();

    try {
      final gateway = service as BluewellDashboardHistoryGateway;

      final days = await gateway.loadHistory(endDate: DateTime.now());

      if (!signedIn || requestId != _historyRequestId) {
        return;
      }

      _trendDays = List.of(days);
    } catch (error) {
      if (kDebugMode) {
        debugPrint('History error: $error');
      }

      if (requestId == _historyRequestId) {
        historyError = 'Unable to load progress data. Please try again.';
      }
    } finally {
      if (requestId == _historyRequestId) {
        historyBusy = false;
        notifyListeners();
      }
    }
  }

  double? _historyMetricValue(DashboardHistoryDay day, TrendMetric metric) {
    return switch (metric) {
      TrendMetric.water => day.waterMl == null ? null : day.waterMl! / 1000,

      TrendMetric.calories => day.caloriesKcal?.toDouble(),

      TrendMetric.heart => day.heartRateBpm?.toDouble(),
    };
  }

  double? _averageRecorded(Iterable<double?> values) {
    final recorded = values.whereType<double>().toList();

    if (recorded.isEmpty) {
      return null;
    }

    return recorded.fold<double>(0, (sum, value) => sum + value) /
        recorded.length;
  }

  // Generate chart values.
  List<double?> historySeries(TrendMetric metric, bool month) {
    if (_trendDays.length < 28) {
      return List<double?>.filled(month ? 4 : 7, null);
    }

    if (!month) {
      return _trendDays
          .skip(_trendDays.length - 7)
          .map((day) => _historyMetricValue(day, metric))
          .toList();
    }

    // Four weekly averages.
    return List.generate(4, (index) {
      final week = _trendDays.skip(index * 7).take(7);

      return _averageRecorded(
        week.map((day) => _historyMetricValue(day, metric)),
      );
    });
  }

  // Calculate the average across recorded days.
  double? historyAverage(TrendMetric metric, bool month) {
    if (_trendDays.isEmpty) return null;

    final days = month
        ? _trendDays
        : _trendDays.skip(math.max(0, _trendDays.length - 7));

    return _averageRecorded(
      days.map((day) => _historyMetricValue(day, metric)),
    );
  }

  // Generate matching chart labels.
  List<String> historyLabels(bool month) {
    if (month) {
      return const ['W1', 'W2', 'W3', 'W4'];
    }

    if (_trendDays.length < 7) {
      return List.filled(7, '');
    }

    return _trendDays
        .skip(_trendDays.length - 7)
        .map((day) => '${day.date.day}/${day.date.month}')
        .toList();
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
    _changed();
  }

  Future<bool> saveGoals({
    required int water,
    required int calories,
    required int steps,
  }) async {
    if (goalsBusy) return false;

    if (dashboardBusy) {
      goalsError = 'Please wait for the dashboard to finish loading.';
      notifyListeners();
      return false;
    }

    if (water <= 0 ||
        calories <= 0 ||
        steps <= 0 ||
        water > 100000 ||
        calories > 100000 ||
        steps > 1000000) {
      goalsError = 'Enter valid daily goals.';
      notifyListeners();
      return false;
    }

    // Preserve existing demo functionality and tests.
    if (!hasDashboardService) {
      goalsError = null;

      setGoals(water: water, calories: calories, steps: steps);

      return true;
    }

    final service = _dashboardService;

    if (!signedIn || service is! BluewellGoalsGateway) {
      goalsError = 'Goal management service unavailable.';
      notifyListeners();
      return false;
    }

    final requestId = ++_goalsRequestId;

    goalsBusy = true;
    goalsError = null;
    notifyListeners();

    try {
      final gateway = service as BluewellGoalsGateway;

      await gateway.saveGoals(water: water, calories: calories, steps: steps);

      if (!signedIn || requestId != _goalsRequestId) {
        return false;
      }

      // Update the UI only after the database confirms the save.
      waterGoal = water;
      calorieGoal = calories;
      stepGoal = steps;

      return true;
    } catch (error) {
      if (kDebugMode) {
        debugPrint('Goal saving error: $error');
      }

      if (requestId == _goalsRequestId) {
        goalsError = 'Unable to save daily goals. Please try again.';
      }

      return false;
    } finally {
      if (requestId == _goalsRequestId) {
        goalsBusy = false;
        notifyListeners();
      }
    }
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
    _changed();
  }

  void addMeal(MealEntry meal) {
    if (meal.name.trim().isEmpty || meal.calories < 0 || meal.calories > 100000)
      throw ArgumentError('Invalid meal');
    _meals.add(meal);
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
}
