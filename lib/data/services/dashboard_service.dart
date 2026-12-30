import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/dashboard_snapshot.dart';

abstract interface class BluewellDashboardGateway {
  Future<DashboardSnapshot> loadDashboard({required DateTime date});
}

abstract interface class BluewellDashboardHistoryGateway {
  Future<List<DashboardHistoryDay>> loadHistory({required DateTime endDate});
}

abstract interface class BluewellGoalsGateway {
  Future<void> saveGoals({
    required int water,
    required int calories,
    required int steps,
  });
}

class DashboardService
    implements
        BluewellDashboardGateway,
        BluewellDashboardHistoryGateway,
        BluewellGoalsGateway {
  DashboardService({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  @override
  Future<DashboardSnapshot> loadDashboard({required DateTime date}) async {
    final user = _client.auth.currentUser;

    if (user == null || _client.auth.currentSession == null) {
      throw StateError('User is not authenticated.');
    }

    final userId = user.id;

    // Determine the local day.
    final localDate = date.toLocal();

    final startOfDay = DateTime(localDate.year, localDate.month, localDate.day);

    final endOfDay = DateTime(
      localDate.year,
      localDate.month,
      localDate.day + 1,
    );

    // Convert timestamps to UTC.
    final startUtc = startOfDay.toUtc().toIso8601String();
    final endUtc = endOfDay.toUtc().toIso8601String();

    final recordDate =
        '${startOfDay.year.toString().padLeft(4, '0')}-'
        '${startOfDay.month.toString().padLeft(2, '0')}-'
        '${startOfDay.day.toString().padLeft(2, '0')}';

    // Retrieve all dashboard records concurrently.
    final results = await Future.wait<Object?>([
      // Goals
      _client
          .from('goals')
          .select('water_goal_ml, calorie_goal_kcal, step_goal')
          .eq('user_id', userId)
          .maybeSingle(),

      // Water records
      _client
          .from('water_logs')
          .select('id, amount_ml, logged_at')
          .eq('user_id', userId)
          .gte('logged_at', startUtc)
          .lt('logged_at', endUtc)
          .order('logged_at', ascending: false),

      // Meal records
      _client
          .from('meal_logs')
          .select(
            'id, meal_name, meal_type, calories_kcal, '
            'notes, photo_path, logged_at',
          )
          .eq('user_id', userId)
          .gte('logged_at', startUtc)
          .lt('logged_at', endUtc)
          .order('logged_at', ascending: false),

      // Activity records
      _client
          .from('activity_logs')
          .select(
            'steps, distance_km, '
            'average_heart_rate_bpm, source',
          )
          .eq('user_id', userId)
          .eq('record_date', recordDate)
          .maybeSingle(),
    ]);

    // Extract the results.
    final goals = results[0] as Map<String, dynamic>?;

    final waterRows = results[1] as List<Map<String, dynamic>>;

    final mealRows = results[2] as List<Map<String, dynamic>>;

    final activity = results[3] as Map<String, dynamic>?;

    // Check whether the authenticated account changed.
    if (_client.auth.currentUser?.id != userId) {
      throw StateError('Authentication session changed.');
    }

    // Combine all retrieved data.
    return DashboardSnapshot(
      date: startOfDay,

      waterLogs: List.unmodifiable(waterRows.map(DashboardWaterLog.fromJson)),

      mealLogs: List.unmodifiable(mealRows.map(DashboardMealLog.fromJson)),

      waterGoalMl: (goals?['water_goal_ml'] as num?)?.toInt(),

      calorieGoalKcal: (goals?['calorie_goal_kcal'] as num?)?.toInt(),

      stepGoal: (goals?['step_goal'] as num?)?.toInt(),

      steps: (activity?['steps'] as num?)?.toInt(),

      distanceKm: (activity?['distance_km'] as num?)?.toDouble(),

      averageHeartRateBpm: (activity?['average_heart_rate_bpm'] as num?)
          ?.toInt(),

      activitySource: activity?['source'] as String?,
    );
  }

  String _dateKey(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  @override
  Future<List<DashboardHistoryDay>> loadHistory({
    required DateTime endDate,
  }) async {
    final user = _client.auth.currentUser;

    if (user == null || _client.auth.currentSession == null) {
      throw StateError('User is not authenticated.');
    }

    final userId = user.id;
    final localDate = endDate.toLocal();

    // Last 28 days, including the selected day.
    final start = DateTime(localDate.year, localDate.month, localDate.day - 27);

    final end = DateTime(localDate.year, localDate.month, localDate.day + 1);

    final startUtc = start.toUtc().toIso8601String();
    final endUtc = end.toUtc().toIso8601String();

    // Retrieve all historical records concurrently.
    final results = await Future.wait<Object?>([
      _client
          .from('water_logs')
          .select('amount_ml, logged_at')
          .eq('user_id', userId)
          .gte('logged_at', startUtc)
          .lt('logged_at', endUtc),

      _client
          .from('meal_logs')
          .select('calories_kcal, logged_at')
          .eq('user_id', userId)
          .gte('logged_at', startUtc)
          .lt('logged_at', endUtc),

      _client
          .from('activity_logs')
          .select('record_date, average_heart_rate_bpm')
          .eq('user_id', userId)
          .gte('record_date', _dateKey(start))
          .lt('record_date', _dateKey(end)),
    ]);

    final waterRows = results[0] as List<Map<String, dynamic>>;

    final mealRows = results[1] as List<Map<String, dynamic>>;

    final activityRows = results[2] as List<Map<String, dynamic>>;

    // Group records by local calendar date.
    final waterByDate = <String, int>{};
    final caloriesByDate = <String, int>{};
    final heartByDate = <String, int?>{};

    for (final row in waterRows) {
      final date = DateTime.parse(row['logged_at'] as String).toLocal();

      final key = _dateKey(date);
      final amount = (row['amount_ml'] as num).toInt();

      waterByDate[key] = (waterByDate[key] ?? 0) + amount;
    }

    for (final row in mealRows) {
      final date = DateTime.parse(row['logged_at'] as String).toLocal();

      final key = _dateKey(date);
      final calories = (row['calories_kcal'] as num).toInt();

      caloriesByDate[key] = (caloriesByDate[key] ?? 0) + calories;
    }

    for (final row in activityRows) {
      final key = row['record_date'] as String;

      heartByDate[key] = (row['average_heart_rate_bpm'] as num?)?.toInt();
    }

    if (_client.auth.currentUser?.id != userId) {
      throw StateError('Authentication session changed.');
    }

    // Return one object for every calendar day.
    return List.unmodifiable(
      List.generate(28, (index) {
        final date = DateTime(start.year, start.month, start.day + index);

        final key = _dateKey(date);

        return DashboardHistoryDay(
          date: date,
          waterMl: waterByDate[key],
          caloriesKcal: caloriesByDate[key],
          heartRateBpm: heartByDate[key],
        );
      }),
    );
  }

  @override
  Future<void> saveGoals({
    required int water,
    required int calories,
    required int steps,
  }) async {
    final user = _client.auth.currentUser;

    if (user == null || _client.auth.currentSession == null) {
      throw StateError('User is not authenticated.');
    }

    if (water <= 0 || calories <= 0 || steps <= 0) {
      throw ArgumentError('Daily goals must be positive.');
    }

    await _client.from('goals').upsert({
      'user_id': user.id,
      'water_goal_ml': water,
      'calorie_goal_kcal': calories,
      'step_goal': steps,
    }, onConflict: 'user_id');
  }
}
