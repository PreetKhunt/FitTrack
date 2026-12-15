import 'dart:async';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/activity.dart';

class StepTrackingService {
  StreamSubscription<StepCount>? _stepCountStream;
  final StreamController<int> _stepsController = StreamController<int>.broadcast();
  final StreamController<Activity> _activityController = StreamController<Activity>.broadcast();
  
  int _currentSteps = 0;
  int _sessionStartSteps = 0;
  DateTime? _sessionStartTime;
  bool _isWalking = false;
  Timer? _sessionTimer;

  Stream<int> get stepsStream => _stepsController.stream;
  Stream<Activity> get activityStream => _activityController.stream;
  int get currentSteps => _currentSteps;

  Future<bool> initialize() async {
    if (await Permission.activityRecognition.request().isGranted) {
      _stepCountStream = Pedometer.stepCountStream.listen(_onStepCount);
      return true;
    }
    return false;
  }

  void _onStepCount(StepCount event) {
    final newSteps = event.steps;
    final stepDiff = newSteps - _currentSteps;
    
    _currentSteps = newSteps;
    _stepsController.add(_currentSteps);

    if (stepDiff > 0) {
      _handleWalkingDetection();
    }
  }

  void _handleWalkingDetection() {
    if (!_isWalking) {
      _startWalkingSession();
    }
    
    _sessionTimer?.cancel();
    _sessionTimer = Timer(const Duration(minutes: 2), _endWalkingSession);
  }

  void _startWalkingSession() {
    _isWalking = true;
    _sessionStartSteps = _currentSteps;
    _sessionStartTime = DateTime.now();
  }

  void _endWalkingSession() {
    if (_isWalking && _sessionStartTime != null) {
      final sessionSteps = _currentSteps - _sessionStartSteps;
      if (sessionSteps > 10) {
        final duration = DateTime.now().difference(_sessionStartTime!).inMinutes;
        final heartPoints = _calculateHeartPoints(duration, sessionSteps);
        
        final activity = Activity(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          startTime: _sessionStartTime!,
          endTime: DateTime.now(),
          steps: sessionSteps,
          type: 'walking',
          label: _getTimeBasedLabel(_sessionStartTime!),
          heartPoints: heartPoints,
        );
        _activityController.add(activity);
      }
    }
    _isWalking = false;
    _sessionTimer?.cancel();
  }

  int _calculateHeartPoints(int durationMinutes, int steps) {
    // Google Fit awards 1 heart point per minute of moderate activity
    // Assume moderate activity if walking pace > 100 steps/minute
    final stepsPerMinute = durationMinutes > 0 ? steps / durationMinutes : 0;
    return stepsPerMinute > 100 ? durationMinutes : (durationMinutes * 0.5).round();
  }

  String _getTimeBasedLabel(DateTime time) {
    final hour = time.hour;
    if (hour >= 5 && hour < 12) return 'Morning walk';
    if (hour >= 12 && hour < 17) return 'Afternoon walk';
    if (hour >= 17 && hour < 21) return 'Evening walk';
    return 'Night walk';
  }

  void dispose() {
    _stepCountStream?.cancel();
    _sessionTimer?.cancel();
    _stepsController.close();
    _activityController.close();
  }
}