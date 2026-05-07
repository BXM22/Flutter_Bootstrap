import 'muscle_group.dart';
import 'workout_set.dart';

class Exercise {
  const Exercise({
    required this.name,
    required this.muscle,
    this.sets = const [],
  });

  final String name;
  final MuscleGroup muscle;
  final List<WorkoutSet> sets;

  int get setCount => sets.length;
  double get totalVolume => sets.fold<double>(0, (a, s) => a + s.volume);

  double get successRate {
    if (sets.isEmpty) return 0;
    final done = sets.where((s) => s.completed).length;
    return done / sets.length;
  }

  Exercise copyWith({String? name, MuscleGroup? muscle, List<WorkoutSet>? sets}) {
    return Exercise(
      name: name ?? this.name,
      muscle: muscle ?? this.muscle,
      sets: sets ?? this.sets,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'muscle': muscle.name,
      'sets': sets.map((s) => s.toMap()).toList(),
    };
  }

  static Exercise fromMap(Map<String, dynamic> m) {
    return Exercise(
      name: m['name'] as String? ?? 'Exercise',
      muscle: MuscleGroup.fromKey(m['muscle'] as String? ?? 'chest'),
      sets: (m['sets'] as List<dynamic>?)
              ?.map((e) => WorkoutSet.fromMap(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }
}
