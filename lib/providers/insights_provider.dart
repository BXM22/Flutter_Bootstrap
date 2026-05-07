import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/workout.dart';
import '../services/fatigue_engine.dart';
import '../services/recommendation_engine.dart';
import 'workout_provider.dart';

final fatigueEngineProvider = Provider<FatigueEngine>(
  (ref) => FatigueEngine(),
);

final recommendationEngineProvider = Provider<RecommendationEngine>(
  (ref) => const RecommendationEngine(),
);

final progressionEngineProvider = Provider<ProgressionEngine>(
  (ref) => ProgressionEngine(),
);

final fatigueSnapshotProvider = Provider<FatigueSnapshot>((ref) {
  final workouts = ref.watch(workoutsStreamProvider).valueOrNull ?? const <Workout>[];
  return ref.watch(fatigueEngineProvider).evaluate(workouts, DateTime.now());
});

final recommendationProvider = Provider((ref) {
  final snap = ref.watch(fatigueSnapshotProvider);
  return ref.watch(recommendationEngineProvider).build(snap);
});

final weeklySummaryProvider = Provider<String>((ref) {
  final workouts = ref.watch(workoutsStreamProvider).valueOrNull ?? const <Workout>[];
  final now = DateTime.now();
  final start = now.subtract(const Duration(days: 7));
  var sessions = 0;
  var vol = 0.0;
  for (final w in workouts) {
    if (w.completed && w.date.isAfter(start)) {
      sessions++;
      vol += w.computedTotalVolume;
    }
  }
  return '$sessions sessions · ${vol.round()} kg volume (7d)';
});
