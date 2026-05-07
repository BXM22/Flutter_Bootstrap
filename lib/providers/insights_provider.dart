import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/workout.dart';
import '../services/fatigue_engine.dart';
import '../services/recommendation_engine.dart';
import 'workout_provider.dart';

List<Workout> _mergeWorkouts(List<Workout> remote, List<Workout> local) {
  if (local.isEmpty) return remote;
  if (remote.isEmpty) return local;
  final map = <String, Workout>{};
  for (final w in remote) {
    map[w.id] = w;
  }
  for (final w in local) {
    final existing = map[w.id];
    if (existing == null) {
      map[w.id] = w;
    } else {
      // Prefer the "more complete" record.
      if (!existing.completed && w.completed) {
        map[w.id] = w;
      } else if (existing.completed == w.completed) {
        map[w.id] = w.date.isAfter(existing.date) ? w : existing;
      }
    }
  }
  final list = map.values.toList()..sort((a, b) => b.date.compareTo(a.date));
  return list;
}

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
  final remote =
      ref.watch(workoutsStreamProvider).valueOrNull ?? const <Workout>[];
  final local = ref.watch(localWorkoutsProvider);
  final workouts = _mergeWorkouts(remote, local);
  return ref.watch(fatigueEngineProvider).evaluate(workouts, DateTime.now());
});

final recommendationProvider = Provider((ref) {
  final snap = ref.watch(fatigueSnapshotProvider);
  return ref.watch(recommendationEngineProvider).build(snap);
});

final weeklySummaryProvider = Provider<String>((ref) {
  final remote =
      ref.watch(workoutsStreamProvider).valueOrNull ?? const <Workout>[];
  final local = ref.watch(localWorkoutsProvider);
  final workouts = _mergeWorkouts(remote, local);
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
