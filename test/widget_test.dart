// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:fittrack/main.dart';
import 'package:fittrack/models/user_profile.dart';
import 'package:fittrack/services/activity_repository.dart';
import 'package:fittrack/services/step_tracking_service.dart';

void main() {
  testWidgets('FitTrack app loads correctly', (WidgetTester tester) async {
    final repository = _TestActivityRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          activityRepositoryProvider.overrideWithValue(repository),
          stepTrackingServiceProvider.overrideWithValue(
            _NoopStepTrackingService(repository),
          ),
          currentStepsProvider.overrideWith((ref) => Stream.value(12)),
        ],
        child: const FitTrackApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('FitTrack'), findsOneWidget);
    expect(find.text('Today\'s Activity'), findsOneWidget);
    expect(find.text('Steps'), findsOneWidget);
  });
}

class _TestActivityRepository extends ActivityRepository {
  @override
  Future<void> init() async {}

  @override
  UserProfile getUserProfile() => UserProfile.defaultProfile();
}

class _NoopStepTrackingService extends StepTrackingService {
  _NoopStepTrackingService(super.repository);

  @override
  Future<void> startTracking() async {}
}
