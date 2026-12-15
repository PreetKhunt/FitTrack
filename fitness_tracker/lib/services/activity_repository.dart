import 'package:hive_flutter/hive_flutter.dart';
import '../models/activity.dart';
import '../models/user_profile.dart';
import '../models/daily_summary.dart';

class ActivityRepository {
  static const String _activitiesBox = 'activities';
  static const String _profileBox = 'profile';
  static const String _summariesBox = 'summaries';

  Box<Activity>? _activities;
  Box<UserProfile>? _profile;
  Box<DailySummary>? _summaries;

  Future<void> initialize() async {
    await Hive.initFlutter();
    
    Hive.registerAdapter(ActivityAdapter());
    Hive.registerAdapter(UserProfileAdapter());
    Hive.registerAdapter(DailySummaryAdapter());

    _activities = await Hive.openBox<Activity>(_activitiesBox);
    _profile = await Hive.openBox<UserProfile>(_profileBox);
    _summaries = await Hive.openBox<DailySummary>(_summariesBox);
  }

  Future<void> saveActivity(Activity activity) async {
    await _activities?.put(activity.id, activity);
    await _updateDailySummary(activity);
  }

  List<Activity> getActivitiesForDate(DateTime date) {
    final activities = _activities?.values.toList() ?? [];
    return activities.where((activity) {
      return activity.startTime.year == date.year &&
             activity.startTime.month == date.month &&
             activity.startTime.day == date.day;
    }).toList()..sort((a, b) => b.startTime.compareTo(a.startTime));
  }

  UserProfile getProfile() {
    return _profile?.get('user') ?? UserProfile();
  }

  UserProfile getUserProfile() {
    return getProfile();
  }

  Future<void> saveProfile(UserProfile profile) async {
    await _profile?.put('user', profile);
  }

  DailySummary? getDailySummary(DateTime date) {
    final key = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    return _summaries?.get(key);
  }

  Future<void> _updateDailySummary(Activity activity) async {
    final date = DateTime(activity.startTime.year, activity.startTime.month, activity.startTime.day);
    final key = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    
    final activities = getActivitiesForDate(date);
    
    final totalSteps = activities.fold(0, (sum, act) => sum + act.steps);
    final activeMinutes = activities.fold(0, (sum, act) => sum + act.duration.round());
    final totalDistance = activities.fold(0.0, (sum, act) => sum + act.distance);
    final totalCalories = activities.fold(0.0, (sum, act) => sum + act.calories);
    final totalHeartPoints = activities.fold(0, (sum, act) => sum + act.heartPoints);

    final summary = DailySummary(
      date: date,
      totalSteps: totalSteps,
      activeMinutes: activeMinutes,
      totalDistance: totalDistance,
      totalCalories: totalCalories,
      totalHeartPoints: totalHeartPoints,
    );

    await _summaries?.put(key, summary);
  }

  List<DailySummary> getWeeklySummaries() {
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));
    final summaries = <DailySummary>[];

    for (int i = 0; i < 7; i++) {
      final date = weekStart.add(Duration(days: i));
      final summary = getDailySummary(date);
      if (summary != null) {
        summaries.add(summary);
      }
    }

    return summaries;
  }
}