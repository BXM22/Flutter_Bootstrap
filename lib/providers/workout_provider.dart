import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/workout.dart';
import '../repositories/workout_repository.dart';
import '../services/firestore_service.dart';

class LocalWorkoutsNotifier extends StateNotifier<List<Workout>> {
  LocalWorkoutsNotifier() : super(const []);

  void upsert(Workout w) {
    final next = [...state];
    final i = next.indexWhere((x) => x.id == w.id);
    if (i >= 0) {
      next[i] = w;
    } else {
      next.add(w);
    }
    next.sort((a, b) => b.date.compareTo(a.date));
    state = next;
  }

  void removeById(String id) {
    state = state.where((w) => w.id != id).toList(growable: false);
  }
}

final firestoreProvider = Provider<FirebaseFirestore>(
  (ref) => FirebaseFirestore.instance,
);

final authProvider = Provider<FirebaseAuth>(
  (ref) => FirebaseAuth.instance,
);

final firestoreServiceProvider = Provider<FirestoreService>(
  (ref) => FirestoreService(
    ref.watch(firestoreProvider),
    ref.watch(authProvider),
  ),
);

final workoutRepositoryProvider = Provider<WorkoutRepository>(
  (ref) => WorkoutRepository(
    ref.watch(firestoreServiceProvider),
    ref.watch(authProvider),
  ),
);

final localWorkoutsProvider =
    StateNotifierProvider<LocalWorkoutsNotifier, List<Workout>>(
  (ref) => LocalWorkoutsNotifier(),
);

final workoutsStreamProvider = StreamProvider<List<Workout>>((ref) {
  return ref.watch(workoutRepositoryProvider).watchWorkouts();
});

typedef StreakUpdater = Future<void> Function(DateTime workoutDay);

/// Updates streak document after a completed workout.
final streakUpdaterProvider = Provider<StreakUpdater>((ref) {
  final repo = ref.watch(workoutRepositoryProvider);
  return (workoutDay) async {
    final data = await repo.getProfile();
    final lastStr = data?['lastWorkoutDay'] as String?;
    final currentStreak = (data?['streakCount'] as num?)?.toInt() ?? 0;
    final today = _dayKey(workoutDay);
    if (lastStr == today) return;

    final workoutDate = DateTime(workoutDay.year, workoutDay.month, workoutDay.day);
    int next = 1;
    if (lastStr != null && lastStr.isNotEmpty) {
      final parts = lastStr.split('-');
      if (parts.length == 3) {
        final lastDate = DateTime(
          int.tryParse(parts[0]) ?? 0,
          int.tryParse(parts[1]) ?? 1,
          int.tryParse(parts[2]) ?? 1,
        );
        final diff = workoutDate.difference(lastDate).inDays;
        if (diff == 0) return;
        if (diff == 1) next = currentStreak + 1;
      }
    }
    await repo.updateProfile({
      'streakCount': next,
      'lastWorkoutDay': today,
    });
  };
});

String _dayKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

final mainTabIndexProvider = StateProvider<int>((ref) => 0);

final streakCountProvider = FutureProvider<int>((ref) async {
  final repo = ref.watch(workoutRepositoryProvider);
  final data = await repo.getProfile();
  return (data?['streakCount'] as num?)?.toInt() ?? 0;
});
