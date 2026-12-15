import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

import 'package:fittrack/models/activity.dart';

void main() {
  late Directory testDirectory;

  setUp(() async {
    testDirectory = await Directory.systemTemp.createTemp('fittrack_test_');
    Hive.init(testDirectory.path);
    Hive.registerAdapter(ActivityAdapter());
    Hive.registerAdapter(ActivityTypeAdapter());
  });

  tearDown(() async {
    await Hive.close();
    await testDirectory.delete(recursive: true);
  });

  test('manual activity calories survive Hive storage', () async {
    final box = await Hive.openBox<Activity>('activities');
    final activity = Activity(
      id: 'manual-activity',
      name: 'Walking',
      startTime: DateTime(2026, 12, 15, 9),
      endTime: DateTime(2026, 12, 15, 10),
      distance: 2.4,
      steps: 3000,
      heartPoints: 5,
      type: ActivityType.walking,
      calories: 125,
    );

    await box.put(activity.id, activity);
    await box.close();

    final reopenedBox = await Hive.openBox<Activity>('activities');
    expect(reopenedBox.get(activity.id)?.calories, 125);
  });
}
