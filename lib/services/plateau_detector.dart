import '../models/workout.dart';

/// True when the last [sessions] logged sessions for this lift show
/// no increase in heaviest completed set.
bool looksLikePlateau(
  String exerciseName,
  List<Workout> history, {
  int sessions = 3,
}) {
  final maxPerSession = <double>[];
  for (final w in history) {
    if (!w.completed) continue;
    final matches =
        w.exercises.where((e) => e.name.toLowerCase() == exerciseName.toLowerCase());
    if (matches.isEmpty) continue;
    final e = matches.first;
    final done = e.sets.where((s) => s.completed);
    if (done.isEmpty) continue;
    final m = done.map((s) => s.weight).reduce((a, b) => a > b ? a : b);
    maxPerSession.add(m);
    if (maxPerSession.length >= sessions) break;
  }
  if (maxPerSession.length < sessions) return false;
  final first = maxPerSession.first;
  return maxPerSession.every((v) => v == first);
}
