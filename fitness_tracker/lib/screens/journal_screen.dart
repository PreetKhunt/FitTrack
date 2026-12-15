import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../models/activity.dart';
import '../models/daily_summary.dart';
import '../services/activity_repository.dart';
import '../widgets/activity_ring.dart';
import '../main.dart';

class JournalScreen extends ConsumerWidget {
  const JournalScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repository = ref.read(activityRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Journal'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDaySection(repository, DateTime.now(), 'Today'),
            const SizedBox(height: 16),
            _buildDaySection(repository,
                DateTime.now().subtract(const Duration(days: 1)), 'Yesterday'),
            const SizedBox(height: 16),
            ..._buildPreviousDays(repository),
          ],
        ),
      ),
    );
  }

  Widget _buildDaySection(
      ActivityRepository repository, DateTime date, String label) {
    final activities = repository.getActivitiesForDate(date);
    final summary = repository.getDailySummary(date);

    if (activities.isEmpty && summary == null) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildDayHeader(date, label, summary),
        const SizedBox(height: 12),
        if (activities.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            child: const Text(
              'No activities recorded',
              style: TextStyle(color: Colors.grey),
            ),
          )
        else
          ...activities.map((activity) => _buildActivityCard(activity)),
      ],
    );
  }

  Widget _buildDayHeader(DateTime date, String label, DailySummary? summary) {
    final steps = summary?.totalSteps ?? 0;
    final heartPoints = summary?.totalHeartPoints ?? 0;
    final progress = steps > 0 ? (steps / 10000).clamp(0.0, 1.0) : 0.0;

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
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (label != 'Today' && label != 'Yesterday')
                  Text(
                    DateFormat('MMM d, yyyy').format(date),
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                  ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  const Icon(Icons.directions_walk,
                      size: 16, color: Colors.blue),
                  const SizedBox(width: 4),
                  Text('$steps steps'),
                  const SizedBox(width: 12),
                  const Icon(Icons.favorite, size: 16, color: Colors.red),
                  const SizedBox(width: 4),
                  Text('$heartPoints pts'),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: 40,
                height: 40,
                child: ActivityRing(
                  progress: progress,
                  color: Colors.blue,
                  size: 40,
                  strokeWidth: 4,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActivityCard(Activity activity) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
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
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.green.withAlpha(26),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.directions_walk,
              color: Colors.green,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity.label,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat('h:mm a').format(activity.startTime),
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      '${activity.distance.toStringAsFixed(2)} km',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${activity.duration.round()} min',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Row(
                children: [
                  const Icon(Icons.directions_walk,
                      size: 14, color: Colors.blue),
                  const SizedBox(width: 4),
                  Text(
                    '${activity.steps}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(Icons.favorite, size: 14, color: Colors.red),
                  const SizedBox(width: 4),
                  Text(
                    '${activity.heartPoints}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _buildPreviousDays(ActivityRepository repository) {
    final widgets = <Widget>[];
    for (int i = 2; i < 7; i++) {
      final date = DateTime.now().subtract(Duration(days: i));
      final activities = repository.getActivitiesForDate(date);
      final summary = repository.getDailySummary(date);

      if (activities.isNotEmpty || summary != null) {
        widgets.add(_buildDaySection(
            repository, date, DateFormat('EEEE').format(date)));
        widgets.add(const SizedBox(height: 16));
      }
    }
    return widgets;
  }
}
