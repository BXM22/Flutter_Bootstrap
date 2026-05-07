import 'muscle_group.dart';
import 'exercise.dart';
import 'workout_set.dart';

/// A reusable workout blueprint (display + building [Exercise] rows).
class WorkoutPlan {
  const WorkoutPlan({
    required this.id,
    required this.listTitle,
    required this.description,
    required this.sections,
  });

  final String id;
  final String listTitle;
  final String description;
  final List<WorkoutPlanSection> sections;

  Iterable<WorkoutPlanExercise> get flatExercises sync* {
    for (final s in sections) {
      yield* s.exercises;
    }
  }
}

class WorkoutPlanSection {
  const WorkoutPlanSection({
    required this.title,
    required this.exercises,
  });

  final String title;
  final List<WorkoutPlanExercise> exercises;
}

class WorkoutPlanExercise {
  const WorkoutPlanExercise({
    required this.leadingSymbol,
    required this.cardHeading,
    required this.logName,
    required this.prescription,
    required this.focusLines,
    this.movementCue,
    this.optionalHint,
    required this.setCount,
    required this.defaultReps,
    this.muscle = MuscleGroup.legs,
  });

  final String leadingSymbol;
  final String cardHeading;
  final String logName;
  final String prescription;
  final List<String> focusLines;
  final String? movementCue;
  final String? optionalHint;
  final int setCount;
  final int defaultReps;
  final MuscleGroup muscle;

  Exercise toExercise() {
    final sets = List<WorkoutSet>.generate(
      setCount,
      (_) => WorkoutSet(
        reps: defaultReps,
        weight: 20,
        completed: false,
      ),
    );
    return Exercise(name: logName, muscle: muscle, sets: sets);
  }
}
