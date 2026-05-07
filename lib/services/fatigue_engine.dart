import '../models/muscle_fatigue.dart';
import '../models/muscle_group.dart' show MuscleGroup, fatigueFactorForMuscle;
import '../models/workout.dart';

/// Rolling-window fatigue from weekly volume, frequency, and per-muscle stress.
class FatigueSnapshot {
  const FatigueSnapshot({
    required this.recoveryScore,
    required this.fatigueRaw,
    required this.weeklyVolume,
    required this.daysTrainedInWindow,
    required this.muscleFatigue,
  });

  /// 0–100, higher is better recovery capacity.
  final double recoveryScore;

  /// Unbounded-ish fatigue scalar before clamping into recovery score.
  final double fatigueRaw;

  final double weeklyVolume;
  final int daysTrainedInWindow;
  final MuscleFatigueState muscleFatigue;
}

class FatigueEngine {
  FatigueEngine({
    this.windowDays = 7,
    this.volumeNormalization = 1000,
    this.dayPenalty = 5,
  });

  final int windowDays;
  final double volumeNormalization;
  final double dayPenalty;

  FatigueSnapshot evaluate(List<Workout> workouts, DateTime now) {
    final windowStart = now.subtract(Duration(days: windowDays));
    final inWindow = workouts.where((w) => w.date.isAfter(windowStart)).toList();

    double weeklyVolume = 0;
    final trainedDays = <String>{};
    final muscleLoad = <MuscleGroup, double>{
      for (final g in MuscleGroup.values) g: 0,
    };

    for (final w in inWindow) {
      if (!w.completed) continue;
      weeklyVolume += w.computedTotalVolume;
      trainedDays.add(_dayKey(w.date));
      for (final ex in w.exercises) {
        final vol = ex.totalVolume;
        final factor = fatigueFactorForMuscle(ex.muscle);
        muscleLoad[ex.muscle] = (muscleLoad[ex.muscle] ?? 0) + vol * factor;
      }
    }

    final daysTrained = trainedDays.length;
    final fatigue =
        (weeklyVolume / volumeNormalization) + (daysTrained * dayPenalty);

    /// Normalize muscle scores to 0–100-ish for display bars.
    final maxLoad = muscleLoad.values.fold<double>(
      0,
      (a, b) => a > b ? a : b,
    );
    final normalized = <MuscleGroup, double>{};
    for (final e in muscleLoad.entries) {
      normalized[e.key] =
          maxLoad <= 0 ? 0 : (e.value / maxLoad * 100).clamp(0, 100);
    }

    final recovery = (100 - fatigue).clamp(0, 100).toDouble();

    return FatigueSnapshot(
      recoveryScore: recovery,
      fatigueRaw: fatigue,
      weeklyVolume: weeklyVolume,
      daysTrainedInWindow: daysTrained,
      muscleFatigue: MuscleFatigueState(normalized),
    );
  }

  String _dayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}
