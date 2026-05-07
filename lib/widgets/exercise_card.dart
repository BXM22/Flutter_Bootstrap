import 'package:flutter/material.dart';

import '../models/exercise.dart';
import '../models/workout_set.dart';
import 'set_tile.dart';

class ExerciseCard extends StatelessWidget {
  const ExerciseCard({
    super.key,
    required this.exercise,
    required this.exerciseIndex,
    required this.onAddSet,
    required this.onRemoveExercise,
    required this.onSetChanged,
    required this.onRemoveSet,
    this.suggestedNextWeight,
    this.onRestPressed,
  });

  final Exercise exercise;
  final int exerciseIndex;
  final VoidCallback onAddSet;
  final VoidCallback onRemoveExercise;
  final void Function(int setIndex, WorkoutSet set) onSetChanged;
  final void Function(int setIndex) onRemoveSet;
  final double? suggestedNextWeight;
  final VoidCallback? onRestPressed;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    exercise.name,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                IconButton(
                  onPressed: onRestPressed,
                  icon: const Icon(Icons.timer_outlined),
                  tooltip: 'Rest timer',
                ),
                IconButton(
                  onPressed: onRemoveExercise,
                  icon: const Icon(Icons.delete_outline),
                  tooltip: 'Remove exercise',
                ),
              ],
            ),
            if (suggestedNextWeight != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  'Suggested next load: ${suggestedNextWeight!.toStringAsFixed(1)} kg',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),
              ),
            ...List.generate(exercise.sets.length, (i) {
              return SetTile(
                key: ValueKey('${exercise.name}-$i-${exercise.sets[i].hashCode}'),
                index: i,
                set: exercise.sets[i],
                suggestedWeight: i == 0 ? suggestedNextWeight : null,
                onChanged: (s) => onSetChanged(i, s),
                onDelete: () => onRemoveSet(i),
              );
            }),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: onAddSet,
              icon: const Icon(Icons.add),
              label: const Text('Add set'),
            ),
          ],
        ),
      ),
    );
  }
}
