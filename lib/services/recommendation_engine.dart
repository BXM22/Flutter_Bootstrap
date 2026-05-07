import '../models/exercise.dart';
import '../models/muscle_group.dart';
import '../models/workout.dart';
import 'fatigue_engine.dart';

enum RecommendationSeverity { rest, caution, ok }

class Recommendation {
  const Recommendation({
    required this.headline,
    required this.detail,
    required this.severity,
  });

  final String headline;
  final String detail;
  final RecommendationSeverity severity;
}

class RecommendationEngine {
  const RecommendationEngine({
    this.recoveryRestThreshold = 40,
    this.muscleAvoidThreshold = 70,
    this.chestAvoidThreshold = 70,
  });

  final double recoveryRestThreshold;
  final double muscleAvoidThreshold;
  final double chestAvoidThreshold;

  Recommendation build(FatigueSnapshot snapshot) {
    if (snapshot.recoveryScore < recoveryRestThreshold) {
      return const Recommendation(
        headline: 'Rest day',
        detail:
            'Recovery score is low. Light walking or mobility only — your body needs time.',
        severity: RecommendationSeverity.rest,
      );
    }

    final chest = snapshot.muscleFatigue.scores[MuscleGroup.chest] ?? 0;
    if (chest > chestAvoidThreshold) {
      return const Recommendation(
        headline: 'Ease off chest',
        detail:
            'Chest fatigue is high. Train back, legs, or shoulders instead today.',
        severity: RecommendationSeverity.caution,
      );
    }

    for (final e in snapshot.muscleFatigue.scores.entries) {
      if (e.value > muscleAvoidThreshold && e.key != MuscleGroup.chest) {
        return Recommendation(
          headline: 'Rotate ${e.key.label.toLowerCase()}',
          detail:
              '${e.key.label} needs recovery. Pick exercises that bias other groups.',
          severity: RecommendationSeverity.caution,
        );
      }
    }

    return const Recommendation(
      headline: 'Train normally',
      detail:
          'Recovery looks solid. Follow your plan and aim for clean reps.',
      severity: RecommendationSeverity.ok,
    );
  }
}

/// Progressive overload suggestions from recent performance.
class ProgressionEngine {
  ProgressionEngine({
    this.successHigh = 0.8,
    this.successLow = 0.5,
    this.upMultiplier = 1.05,
    this.downMultiplier = 0.9,
    this.minWeight = 5,
    this.maxJumpPercent = 0.10,
  });

  final double successHigh;
  final double successLow;
  final double upMultiplier;
  final double downMultiplier;
  final double minWeight;
  final double maxJumpPercent;

  /// Best-effort last completed weight for [exerciseName]; null if unknown.
  double? lastMainWorkingWeight(String exerciseName, List<Workout> history) {
    final matches = <Workout>[];
    for (final w in history) {
      if (!w.completed) continue;
      for (final ex in w.exercises) {
        if (ex.name.toLowerCase() == exerciseName.toLowerCase() &&
            ex.sets.isNotEmpty) {
          matches.add(w);
          break;
        }
      }
    }
    matches.sort((a, b) => b.date.compareTo(a.date));
    if (matches.isEmpty) return null;
    final last = matches.first;
    final ex = last.exercises.firstWhere(
      (e) => e.name.toLowerCase() == exerciseName.toLowerCase(),
    );
    final completedSets = ex.sets.where((s) => s.completed).toList();
    if (completedSets.isEmpty) return null;
    final maxW = completedSets
        .map((s) => s.weight)
        .reduce((a, b) => a > b ? a : b);
    return maxW;
  }

  /// Suggested next weight after last session (same exercise).
  double suggestNextWeight(String exerciseName, List<Workout> history) {
    final lastWeight = lastMainWorkingWeight(exerciseName, history);
    if (lastWeight == null) return minWeight;

    Workout? lastWorkout;
    for (final w in history) {
      if (!w.completed) continue;
      for (final ex in w.exercises) {
        if (ex.name.toLowerCase() == exerciseName.toLowerCase()) {
          lastWorkout = w;
          break;
        }
      }
      if (lastWorkout != null) break;
    }
    if (lastWorkout == null) return lastWeight;

    final ex = lastWorkout.exercises.firstWhere(
      (e) => e.name.toLowerCase() == exerciseName.toLowerCase(),
    );
    final rate = ex.successRate;
    double next = lastWeight;
    if (rate >= successHigh) {
      next = lastWeight * upMultiplier;
    } else if (rate < successLow) {
      next = lastWeight * downMultiplier;
    }
    final cap = lastWeight * (1 + maxJumpPercent);
    if (next > cap) next = cap;
    if (next < minWeight) next = minWeight;
    return _roundToPlate(next);
  }

  /// Max weight on completed sets for this exercise in the most recent
  /// completed workout that included it. Null if no history.
  double? previousMaxKg(String exerciseName, List<Workout> history) {
    return lastMainWorkingWeight(exerciseName, history);
  }

  /// Sum of volume (kg × reps) on completed sets for this exercise in the
  /// most recent completed workout that included it.
  double? previousSessionVolumeKg(String exerciseName, List<Workout> history) {
    final ex = _lastCompletedExerciseMatch(exerciseName, history);
    if (ex == null) return null;
    var vol = 0.0;
    for (final s in ex.sets.where((s) => s.completed)) {
      vol += s.volume;
    }
    return vol > 0 ? vol : null;
  }

  Exercise? _lastCompletedExerciseMatch(
    String exerciseName,
    List<Workout> history,
  ) {
    final matches = <Workout>[];
    for (final w in history) {
      if (!w.completed) continue;
      for (final ex in w.exercises) {
        if (ex.name.toLowerCase() == exerciseName.toLowerCase()) {
          matches.add(w);
          break;
        }
      }
    }
    matches.sort((a, b) => b.date.compareTo(a.date));
    if (matches.isEmpty) return null;
    final last = matches.first;
    return last.exercises.firstWhere(
      (e) => e.name.toLowerCase() == exerciseName.toLowerCase(),
    );
  }

  double _roundToPlate(double w) {
    if (w <= 20) return (w / 2.5).ceil() * 2.5;
    return (w / 5).ceil() * 5.0;
  }
}
