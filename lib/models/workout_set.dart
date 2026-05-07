class WorkoutSet {
  const WorkoutSet({
    required this.reps,
    required this.weight,
    this.completed = false,
  });

  final int reps;
  final double weight;
  final bool completed;

  double get volume => reps * weight;

  WorkoutSet copyWith({int? reps, double? weight, bool? completed}) {
    return WorkoutSet(
      reps: reps ?? this.reps,
      weight: weight ?? this.weight,
      completed: completed ?? this.completed,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'reps': reps,
      'weight': weight,
      'completed': completed,
    };
  }

  static WorkoutSet fromMap(Map<String, dynamic> m) {
    return WorkoutSet(
      reps: (m['reps'] as num).round(),
      weight: (m['weight'] as num).toDouble(),
      completed: m['completed'] as bool? ?? false,
    );
  }
}
