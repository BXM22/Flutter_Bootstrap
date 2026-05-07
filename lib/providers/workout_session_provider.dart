import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../models/exercise.dart';
import '../models/muscle_group.dart';
import '../models/workout.dart';
import '../models/workout_plan.dart';
import '../models/workout_set.dart';
import 'workout_provider.dart'
    show
        localWorkoutsProvider,
        streakCountProvider,
        streakUpdaterProvider,
        workoutRepositoryProvider;

const _uuid = Uuid();

class WorkoutSessionNotifier extends Notifier<Workout?> {
  final _debounce = _Debouncer(const Duration(milliseconds: 600));

  @override
  Workout? build() => null;

  void beginDraft() {
    state = Workout(
      id: _uuid.v4(),
      date: DateTime.now(),
      exercises: const [],
      completed: false,
    );
    _schedulePersist();
  }

  void beginFromPlan(WorkoutPlan plan) {
    final exercises =
        plan.flatExercises.map((e) => e.toExercise()).toList(growable: false);
    state = Workout(
      id: _uuid.v4(),
      date: DateTime.now(),
      exercises: exercises,
      completed: false,
    );
    _schedulePersist();
  }

  void loadDraft(Workout w) {
    if (w.completed) return;
    state = w;
    _schedulePersist();
  }

  void addExercise(String name, MuscleGroup muscle) {
    final w = state;
    if (w == null) return;
    final next = [
      ...w.exercises,
      Exercise(
        name: name,
        muscle: muscle,
        sets: [
          const WorkoutSet(reps: 8, weight: 20, completed: false),
        ],
      ),
    ];
    state = w.copyWith(exercises: next);
    _schedulePersist();
  }

  void removeExercise(int index) {
    final w = state;
    if (w == null) return;
    final next = [...w.exercises]..removeAt(index);
    state = w.copyWith(exercises: next);
    _schedulePersist();
  }

  void updateExercise(int index, Exercise exercise) {
    final w = state;
    if (w == null) return;
    final next = [...w.exercises];
    next[index] = exercise;
    state = w.copyWith(exercises: next);
    _schedulePersist();
  }

  void addSet(int exerciseIndex) {
    final w = state;
    if (w == null) return;
    final ex = w.exercises[exerciseIndex];
    final last = ex.sets.isNotEmpty ? ex.sets.last : const WorkoutSet(reps: 8, weight: 0);
    final sets = [...ex.sets, last.copyWith(completed: false)];
    updateExercise(exerciseIndex, ex.copyWith(sets: sets));
  }

  void updateSet(int exerciseIndex, int setIndex, WorkoutSet set) {
    final w = state;
    if (w == null) return;
    final ex = w.exercises[exerciseIndex];
    final sets = [...ex.sets];
    sets[setIndex] = set;
    updateExercise(exerciseIndex, ex.copyWith(sets: sets));
  }

  void removeSet(int exerciseIndex, int setIndex) {
    final w = state;
    if (w == null) return;
    final ex = w.exercises[exerciseIndex];
    final sets = [...ex.sets]..removeAt(setIndex);
    updateExercise(exerciseIndex, ex.copyWith(sets: sets));
  }

  Future<void> finishWorkout() async {
    final w = state;
    if (w == null) return;
    final done = w.copyWith(
      completed: true,
      totalVolume: w.computedTotalVolume,
      completedAt: DateTime.now(),
      clearCompletedAt: false,
    );
    state = done;
    final repo = ref.read(workoutRepositoryProvider);
    try {
      await repo.saveWorkout(done);
    } catch (_) {
      // Firebase can be unavailable (auth not enabled, offline, rules).
      // We still keep the session locally so UI stays functional.
    }
    ref.read(localWorkoutsProvider.notifier).upsert(done);
    try {
      await ref.read(streakUpdaterProvider)(done.date);
      ref.invalidate(streakCountProvider);
    } catch (_) {
      // Streak is optional and depends on profile writes (auth/Firestore).
    }
    state = null;
  }

  void discardSession() {
    state = null;
  }

  void _schedulePersist() {
    final w = state;
    if (w == null) return;
    _debounce.run(() async {
      final current = state;
      if (current == null) return;
      final repo = ref.read(workoutRepositoryProvider);
      try {
        await repo.saveWorkout(current);
      } catch (_) {
        // Ignore persistence errors (e.g., auth not enabled yet).
      }
      ref.read(localWorkoutsProvider.notifier).upsert(current);
    });
  }
}

final workoutSessionProvider =
    NotifierProvider<WorkoutSessionNotifier, Workout?>(
  WorkoutSessionNotifier.new,
);

class _Debouncer {
  _Debouncer(this.duration);
  final Duration duration;
  Timer? _timer;

  void run(void Function() action) {
    _timer?.cancel();
    _timer = Timer(duration, action);
  }
}
