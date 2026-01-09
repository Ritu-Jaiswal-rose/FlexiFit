import 'dart:async';
import 'package:pedometer/pedometer.dart';
import 'package:flutter/foundation.dart';

class StepTrackerService {
  static final StepTrackerService _instance = StepTrackerService._internal();
  factory StepTrackerService() => _instance;
  StepTrackerService._internal();

  StreamSubscription<StepCount>? _subscription;

  void startTracking() {
    _subscription = Pedometer.stepCountStream.listen(
      (event) => debugPrint("Steps: ${event.steps}"),
      onError: (error) => debugPrint("Step Tracker Error: $error"),
      cancelOnError: false,
    );
  }

  void stopTracking() {
    _subscription?.cancel(); // Field is now used
    _subscription = null;
  }
}
