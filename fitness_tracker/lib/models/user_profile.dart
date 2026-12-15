import 'package:hive/hive.dart';

part 'user_profile.g.dart';

@HiveType(typeId: 1)
class UserProfile extends HiveObject {
  @HiveField(0)
  String name;

  @HiveField(1)
  int age;

  @HiveField(2)
  double height;

  @HiveField(3)
  double weight;

  @HiveField(4)
  int dailyStepGoal;

  @HiveField(5)
  int weeklyActiveMinutesGoal;

  @HiveField(6)
  String sleepStart;

  @HiveField(7)
  String sleepEnd;

  @HiveField(8)
  int weeklyHeartGoal;

  @HiveField(9)
  String gender;

  @HiveField(10)
  DateTime dateOfBirth;

  UserProfile({
    this.name = 'User',
    this.age = 25,
    this.height = 170.0,
    this.weight = 70.0,
    this.dailyStepGoal = 10000,
    this.weeklyActiveMinutesGoal = 150,
    this.sleepStart = '22:00',
    this.sleepEnd = '07:00',
    this.weeklyHeartGoal = 150,
    this.gender = 'Other',
    DateTime? dateOfBirth,
  }) : dateOfBirth = dateOfBirth ?? DateTime.now().subtract(const Duration(days: 365 * 25));

  factory UserProfile.defaultProfile() {
    return UserProfile();
  }
}