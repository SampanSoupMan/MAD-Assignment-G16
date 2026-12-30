class DashboardWaterLog {
  const DashboardWaterLog({
    required this.id,
    required this.amountMl,
    required this.loggedAt,
  });

  final String id;
  final int amountMl;
  final DateTime loggedAt;

  factory DashboardWaterLog.fromJson(Map<String, dynamic> json) {
    return DashboardWaterLog(
      id: json['id'] as String,
      amountMl: (json['amount_ml'] as num).toInt(),
      loggedAt: DateTime.parse(json['logged_at'] as String),
    );
  }
}

class DashboardMealLog {
  const DashboardMealLog({
    required this.id,
    required this.name,
    required this.type,
    required this.calories,
    required this.loggedAt,
    this.notes = '',
    this.photoPath,
  });

  final String id;
  final String name;
  final String type;
  final int calories;
  final DateTime loggedAt;
  final String notes;
  final String? photoPath;

  factory DashboardMealLog.fromJson(Map<String, dynamic> json) {
    return DashboardMealLog(
      id: json['id'] as String,
      name: json['meal_name'] as String,
      type: json['meal_type'] as String,
      calories: (json['calories_kcal'] as num).toInt(),
      loggedAt: DateTime.parse(json['logged_at'] as String),
      notes: json['notes'] as String? ?? '',
      photoPath: json['photo_path'] as String?,
    );
  }
}

class DashboardSnapshot {
  const DashboardSnapshot({
    required this.date,
    required this.waterLogs,
    required this.mealLogs,
    this.waterGoalMl,
    this.calorieGoalKcal,
    this.stepGoal,
    this.steps,
    this.distanceKm,
    this.averageHeartRateBpm,
    this.activitySource,
  });

  final DateTime date;

  final List<DashboardWaterLog> waterLogs;
  final List<DashboardMealLog> mealLogs;

  final int? waterGoalMl;
  final int? calorieGoalKcal;
  final int? stepGoal;

  final int? steps;
  final double? distanceKm;
  final int? averageHeartRateBpm;
  final String? activitySource;

  int get totalWaterMl => waterLogs.fold(0, (sum, log) => sum + log.amountMl);

  int get totalCaloriesKcal =>
      mealLogs.fold(0, (sum, log) => sum + log.calories);
}

class DashboardHistoryDay {
  const DashboardHistoryDay({
    required this.date,
    this.waterMl,
    this.caloriesKcal,
    this.heartRateBpm,
  });

  final DateTime date;
  final int? waterMl;
  final int? caloriesKcal;
  final int? heartRateBpm;
}
