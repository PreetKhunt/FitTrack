import 'package:hive/hive.dart';

part 'activity.g.dart';

@HiveType(typeId: 0)
class Activity extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime startTime;

  @HiveField(2)
  final DateTime endTime;

  @HiveField(3)
  final int steps;

  @HiveField(4)
  final String type;

  @HiveField(5)
  final String label;

  @HiveField(6)
  final int heartPoints;

  Activity({
    required this.id,
    required this.startTime,
    required this.endTime,
    required this.steps,
    required this.type,
    required this.label,
    this.heartPoints = 0,
  });

  double get duration => endTime.difference(startTime).inMinutes.toDouble();
  double get calories => steps * 0.04;
  double get distance => steps * 0.0008;
}