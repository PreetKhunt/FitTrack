import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'services/step_tracking_service.dart';
import 'services/activity_repository.dart';
import 'models/activity.dart';
import 'models/daily_summary.dart';
import 'models/user_profile.dart';
import 'screens/journal_screen.dart';
import 'screens/profile_screen.dart';
import 'widgets/activity_ring.dart';

final stepTrackingServiceProvider =
    Provider<StepTrackingService>((ref) => StepTrackingService());
final activityRepositoryProvider =
    Provider<ActivityRepository>((ref) => ActivityRepository());

final stepsProvider = StreamProvider<int>((ref) {
  final service = ref.read(stepTrackingServiceProvider);
  return service.stepsStream;
});

final activitiesProvider = StreamProvider<Activity>((ref) {
  final service = ref.read(stepTrackingServiceProvider);
  return service.activityStream;
});

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = ActivityRepository();
  await repository.initialize();
  runApp(
    ProviderScope(
      overrides: [activityRepositoryProvider.overrideWithValue(repository)],
      child: const FitnessApp(),
    ),
  );
}

class FitnessApp extends StatelessWidget {
  const FitnessApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fitness Tracker',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFFF8F9FA),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Colors.black87,
          elevation: 0,
        ),
      ),
      home: const FitnessScreen(),
    );
  }
}

class FitnessScreen extends ConsumerStatefulWidget {
  const FitnessScreen({super.key});

  @override
  ConsumerState<FitnessScreen> createState() => _FitnessScreenState();
}

class _FitnessScreenState extends ConsumerState<FitnessScreen> {
  @override
  void initState() {
    super.initState();
    _initializeServices();
  }

  Future<void> _initializeServices() async {
    final stepService = ref.read(stepTrackingServiceProvider);
    await stepService.initialize();
  }

  @override
  Widget build(BuildContext context) {
    final repository = ref.read(activityRepositoryProvider);
    ref.listen(activitiesProvider, (previous, next) {
      next.whenData((activity) => repository.saveActivity(activity));
    });

    final stepsAsync = ref.watch(stepsProvider);
    final profile = repository.getProfile();
    final today = DateTime.now();
    final summary = repository.getDailySummary(today);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Fitness Tracker'),
        actions: [
          IconButton(
            icon: CircleAvatar(
              radius: 16,
              backgroundColor: Colors.blue,
              child: Text(
                profile.name[0].toUpperCase(),
                style: const TextStyle(color: Colors.white, fontSize: 14),
              ),
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const ProfileScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () => _showInfoDialog(context),
          ),
        ],
      ),
      body: stepsAsync.when(
        data: (steps) => _buildContent(steps, profile, summary),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Text('Error: $error'),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.book),
            label: 'Journal',
          ),
        ],
        onTap: (index) {
          if (index == 1) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const JournalScreen()),
            );
          }
        },
      ),
    );
  }

  Widget _buildContent(int steps, UserProfile profile, DailySummary? summary) {
    final heartPoints = summary?.totalHeartPoints ?? 0;
    final calories = steps * 0.04;
    final distance = steps * 0.0008;
    final moveMinutes = summary?.activeMinutes ?? 0;

    final stepProgress = steps / profile.dailyStepGoal;
    final heartProgress = heartPoints / (profile.weeklyHeartGoal / 7);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildActivityRings(stepProgress, heartProgress, steps, heartPoints),
          const SizedBox(height: 24),
          _buildStatsGrid(steps, calories, distance, moveMinutes),
          const SizedBox(height: 24),
          _buildDailyGoals(profile),
          const SizedBox(height: 24),
          _buildWeeklyTarget(),
        ],
      ),
    );
  }

  Widget _buildActivityRings(
      double stepProgress, double heartProgress, int steps, int heartPoints) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withAlpha(26),
            spreadRadius: 2,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Column(
            children: [
              ActivityRing(
                progress: stepProgress,
                color: Colors.blue,
                size: 100,
              ),
              const SizedBox(height: 8),
              Text(
                '$steps',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                'Steps',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
          Column(
            children: [
              ActivityRing(
                progress: heartProgress,
                color: Colors.red,
                size: 100,
              ),
              const SizedBox(height: 8),
              Text(
                '$heartPoints',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                'Heart Points',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(
      int steps, double calories, double distance, int moveMinutes) {
    return Row(
      children: [
        Expanded(
            child: _buildStatCard(calories.toStringAsFixed(0), 'Calories',
                Icons.local_fire_department, Colors.orange)),
        const SizedBox(width: 12),
        Expanded(
            child: _buildStatCard(distance.toStringAsFixed(2), 'km',
                Icons.straighten, Colors.green)),
        const SizedBox(width: 12),
        Expanded(
            child: _buildStatCard(
                '$moveMinutes', 'Move Minutes', Icons.timer, Colors.purple)),
      ],
    );
  }

  Widget _buildStatCard(
      String value, String label, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withAlpha(26),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyGoals(UserProfile profile) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withAlpha(26),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Your daily goals',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.directions_walk, size: 16, color: Colors.blue),
              const SizedBox(width: 8),
              Text('${profile.dailyStepGoal} steps'),
              const Spacer(),
              const Icon(Icons.favorite, size: 16, color: Colors.red),
              const SizedBox(width: 8),
              Text('${(profile.weeklyHeartGoal / 7).round()} heart points'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyTarget() {
    final repository = ref.read(activityRepositoryProvider);
    final weeklySummaries = repository.getWeeklySummaries();
    final totalSteps =
        weeklySummaries.fold(0, (sum, summary) => sum + summary.totalSteps);
    final totalHeartPoints = weeklySummaries.fold(
        0, (sum, summary) => sum + summary.totalHeartPoints);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withAlpha(26),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Weekly target (last 7 days)',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.directions_walk, size: 16, color: Colors.blue),
              const SizedBox(width: 8),
              Text('$totalSteps steps'),
              const Spacer(),
              const Icon(Icons.favorite, size: 16, color: Colors.red),
              const SizedBox(width: 8),
              Text('$totalHeartPoints heart points'),
            ],
          ),
        ],
      ),
    );
  }

  void _showInfoDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Keep track of your activity'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.favorite, color: Colors.red, size: 48),
            SizedBox(height: 8),
            Text(
              'Heart Points\nPick up the pace to score points',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 16),
            Icon(Icons.directions_walk, color: Colors.blue, size: 48),
            SizedBox(height: 8),
            Text(
              'Steps\nJust keep moving to meet this goal',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Next'),
          ),
        ],
      ),
    );
  }
}
