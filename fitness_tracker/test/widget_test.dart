// Fitness Tracker widget test

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fitness_tracker/main.dart';
import 'package:fitness_tracker/models/activity.dart';
import 'package:fitness_tracker/models/daily_summary.dart';
import 'package:fitness_tracker/models/user_profile.dart';
import 'package:fitness_tracker/services/activity_repository.dart';
import 'package:fitness_tracker/services/step_tracking_service.dart';

void main() {
  testWidgets('Fitness app loads correctly', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activityRepositoryProvider.overrideWithValue(
            _TestActivityRepository(),
          ),
          stepTrackingServiceProvider.overrideWithValue(
            _TestStepTrackingService(),
          ),
        ],
        child: const FitnessApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Fitness Tracker'), findsOneWidget);
    expect(find.text('Your daily goals'), findsOneWidget);
    expect(find.text('Weekly target (last 7 days)'), findsOneWidget);
    expect(find.text('Steps'), findsOneWidget);
  });
}

class _TestActivityRepository extends ActivityRepository {
  @override
  UserProfile getProfile() => UserProfile();

  @override
  DailySummary? getDailySummary(DateTime date) => null;

  @override
  List<DailySummary> getWeeklySummaries() => [];

  @override
  Future<void> saveActivity(Activity activity) async {}
}

class _TestStepTrackingService extends StepTrackingService {
  @override
  Future<bool> initialize() async => true;

  @override
  Stream<int> get stepsStream => Stream<int>.value(0);

  @override
  Stream<Activity> get activityStream => const Stream<Activity>.empty();
}
