import 'package:hive/hive.dart';

part 'daily_summary.g.dart';

@HiveType(typeId: 2)
class DailySummary extends HiveObject {
  @HiveField(0)
  final DateTime date;

  @HiveField(1)
  final int totalSteps;

  @HiveField(2)
  final int activeMinutes;

  @HiveField(3)
  final double totalDistance;

  @HiveField(4)
  final double totalCalories;

  @HiveField(5)
  final int totalHeartPoints;

  DailySummary({
    required this.date,
    required this.totalSteps,
    required this.activeMinutes,
    required this.totalDistance,
    required this.totalCalories,
    this.totalHeartPoints = 0,
  });

  String get dateKey => '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}