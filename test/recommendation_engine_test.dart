import 'package:flutter_bootstrap/models/exercise.dart';
import 'package:flutter_bootstrap/models/muscle_fatigue.dart';
import 'package:flutter_bootstrap/models/muscle_group.dart';
import 'package:flutter_bootstrap/models/workout.dart';
import 'package:flutter_bootstrap/models/workout_set.dart';
import 'package:flutter_bootstrap/services/fatigue_engine.dart';
import 'package:flutter_bootstrap/services/recommendation_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('RecommendationEngine suggests rest when recovery is low', () {
    final snap = FatigueSnapshot(
      recoveryScore: 30,
      fatigueRaw: 70,
      weeklyVolume: 9000,
      daysTrainedInWindow: 7,
      muscleFatigue: MuscleFatigueState({
        for (final g in MuscleGroup.values) g: 10.0,
      }),
    );
    final r = const RecommendationEngine().build(snap);
    expect(r.headline.toLowerCase(), contains('rest'));
  });

  test('RecommendationEngine warns when chest fatigue high', () {
    final scores = {
      for (final g in MuscleGroup.values) g: 10.0,
    };
    scores[MuscleGroup.chest] = 85;
    final snap = FatigueSnapshot(
      recoveryScore: 70,
      fatigueRaw: 30,
      weeklyVolume: 2000,
      daysTrainedInWindow: 3,
      muscleFatigue: MuscleFatigueState(scores),
    );
    final r = const RecommendationEngine().build(snap);
    expect(r.headline.toLowerCase(), contains('chest'));
  });

  test('ProgressionEngine bumps weight after high success rate', () {
    final history = [
      Workout(
        id: 'a',
        date: DateTime(2026, 4, 20),
        completed: true,
        exercises: [
          Exercise(
            name: 'Press',
            muscle: MuscleGroup.shoulders,
            sets: const [
              WorkoutSet(reps: 8, weight: 40, completed: true),
              WorkoutSet(reps: 8, weight: 40, completed: true),
            ],
          ),
        ],
      ),
    ];
    final next = ProgressionEngine().suggestNextWeight('Press', history);
    expect(next, greaterThan(40));
  });
}
