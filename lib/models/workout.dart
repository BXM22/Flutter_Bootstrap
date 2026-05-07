import 'exercise.dart';

class Workout {
  const Workout({
    required this.id,
    required this.date,
    this.exercises = const [],
    this.completed = false,
    this.totalVolume,
    this.completedAt,
  });

  final String id;
  final DateTime date;
  final List<Exercise> exercises;
  final bool completed;
  final int? totalVolume;
  final DateTime? completedAt;

  int get computedTotalVolume {
    if (totalVolume != null) return totalVolume!;
    return exercises.fold<int>(0, (a, e) {
      return a + e.sets.fold<int>(0, (b, s) => b + s.volume.round());
    });
  }

  bool get isEmpty => exercises.isEmpty;

  Workout copyWith({
    String? id,
    DateTime? date,
    List<Exercise>? exercises,
    bool? completed,
    int? totalVolume,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) {
    return Workout(
      id: id ?? this.id,
      date: date ?? this.date,
      exercises: exercises ?? this.exercises,
      completed: completed ?? this.completed,
      totalVolume: totalVolume ?? this.totalVolume,
      completedAt:
          clearCompletedAt ? null : (completedAt ?? this.completedAt),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date.toIso8601String(),
      'exercises': exercises.map((e) => e.toMap()).toList(),
      'completed': completed,
      'totalVolume': totalVolume ?? computedTotalVolume,
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  static Workout fromMap(String id, Map<String, dynamic> m) {
    final dateStr = m['date'] as String?;
    final date = dateStr != null
        ? DateTime.tryParse(dateStr) ?? DateTime.now()
        : DateTime.now();
    return Workout(
      id: id,
      date: date,
      exercises: (m['exercises'] as List<dynamic>?)
              ?.map((e) => Exercise.fromMap(e as Map<String, dynamic>))
              .toList() ??
          const [],
      completed: m['completed'] as bool? ?? false,
      totalVolume: (m['totalVolume'] as num?)?.round(),
      completedAt: m['completedAt'] != null
          ? DateTime.tryParse(m['completedAt'] as String)
          : null,
    );
  }
}
