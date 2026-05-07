import 'muscle_group.dart';

/// Per-muscle load used for UI and recommendations (0–100 scale per spec).
class MuscleFatigueState {
  const MuscleFatigueState(this.scores);

  final Map<MuscleGroup, double> scores;

  double operator [](MuscleGroup m) => scores[m] ?? 0;
}
