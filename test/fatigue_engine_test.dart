import 'package:flutter_bootstrap/models/exercise.dart';
import 'package:flutter_bootstrap/models/muscle_group.dart';
import 'package:flutter_bootstrap/models/workout.dart';
import 'package:flutter_bootstrap/models/workout_set.dart';
import 'package:flutter_bootstrap/services/fatigue_engine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('FatigueEngine lowers recovery when volume and frequency rise', () {
    final now = DateTime(2026, 4, 22);
    final w1 = Workout(
      id: '1',
      date: now.subtract(const Duration(days: 1)),
      completed: true,
      exercises: [
        Exercise(
          name: 'Squat',
          muscle: MuscleGroup.legs,
          sets: const [
            WorkoutSet(reps: 5, weight: 100, completed: true),
          ],
        ),
      ],
    );
    final engine = FatigueEngine();
    final snap = engine.evaluate([w1], now);
    expect(snap.recoveryScore, lessThan(100.0));
    expect(snap.weeklyVolume, greaterThan(0));
  });

  test('FatigueEngine normalizes muscle fatigue to 0-100', () {
    final now = DateTime(2026, 4, 22);
    final w = Workout(
      id: '1',
      date: now,
      completed: true,
      exercises: [
        Exercise(
          name: 'Bench',
          muscle: MuscleGroup.chest,
          sets: const [
            WorkoutSet(reps: 10, weight: 60, completed: true),
          ],
        ),
      ],
    );
    final snap = FatigueEngine().evaluate([w], now);
    final chest = snap.muscleFatigue.scores[MuscleGroup.chest] ?? 0;
    expect(chest, inInclusiveRange(0, 100));
  });
}
