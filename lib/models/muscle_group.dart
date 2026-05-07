enum MuscleGroup {
  chest('Chest'),
  back('Back'),
  shoulders('Shoulders'),
  arms('Arms'),
  legs('Legs'),
  core('Core');

  const MuscleGroup(this.label);
  final String label;

  static MuscleGroup fromKey(String key) {
    return MuscleGroup.values.firstWhere(
      (m) => m.name == key,
      orElse: () => MuscleGroup.chest,
    );
  }
}

double fatigueFactorForMuscle(MuscleGroup group) {
  switch (group) {
    case MuscleGroup.chest:
      return 0.10;
    case MuscleGroup.legs:
      return 0.08;
    case MuscleGroup.back:
      return 0.07;
    case MuscleGroup.shoulders:
      return 0.06;
    case MuscleGroup.arms:
      return 0.05;
    case MuscleGroup.core:
      return 0.04;
  }
}
