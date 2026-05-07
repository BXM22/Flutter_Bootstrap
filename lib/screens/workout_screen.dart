import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/muscle_group.dart';
import '../providers/insights_provider.dart';
import '../providers/workout_provider.dart';
import '../providers/workout_session_provider.dart';
import '../widgets/exercise_card.dart';

class WorkoutScreen extends ConsumerWidget {
  const WorkoutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(workoutSessionProvider);
    final history = ref.watch(workoutsStreamProvider).valueOrNull ?? const [];
    final progression = ref.watch(progressionEngineProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Workout'),
        actions: [
          if (session != null)
            TextButton(
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (c) => AlertDialog(
                    title: const Text('Finish workout?'),
                    content: const Text('Saves to your log and updates stats.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(c, false),
                        child: const Text('Cancel'),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(c, true),
                        child: const Text('Finish'),
                      ),
                    ],
                  ),
                );
                if (ok == true && context.mounted) {
                  await ref.read(workoutSessionProvider.notifier).finishWorkout();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Workout saved')),
                    );
                  }
                }
              },
              child: const Text('Finish'),
            ),
        ],
      ),
      body: session == null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Ready when you are',
                      style: Theme.of(context).textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: () {
                        ref.read(workoutSessionProvider.notifier).beginDraft();
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Start new workout'),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(12),
              children: [
                for (var i = 0; i < session.exercises.length; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: ExerciseCard(
                      exercise: session.exercises[i],
                      exerciseIndex: i,
                      suggestedNextWeight: progression.suggestNextWeight(
                        session.exercises[i].name,
                        history,
                      ),
                      onAddSet: () {
                        ref
                            .read(workoutSessionProvider.notifier)
                            .addSet(i);
                      },
                      onRemoveExercise: () {
                        ref
                            .read(workoutSessionProvider.notifier)
                            .removeExercise(i);
                      },
                      onSetChanged: (si, s) {
                        ref
                            .read(workoutSessionProvider.notifier)
                            .updateSet(i, si, s);
                      },
                      onRemoveSet: (si) {
                        ref
                            .read(workoutSessionProvider.notifier)
                            .removeSet(i, si);
                      },
                      onRestPressed: () {
                        _showRestTimer(context, 90);
                      },
                    ),
                  ),
                FilledButton.tonalIcon(
                  onPressed: () => _showAddExercise(context, ref),
                  icon: const Icon(Icons.fitness_center),
                  label: const Text('Add exercise'),
                ),
              ],
            ),
    );
  }

  void _showRestTimer(BuildContext context, int seconds) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        return _RestTimerBody(initialSeconds: seconds);
      },
    );
  }

  Future<void> _showAddExercise(BuildContext context, WidgetRef ref) async {
    final nameController = TextEditingController();
    MuscleGroup selectedMuscle = MuscleGroup.chest;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) {
        return StatefulBuilder(
          builder: (context, setLocal) {
            return AlertDialog(
              title: const Text('Add exercise'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Name',
                    ),
                    textCapitalization: TextCapitalization.words,
                  ),
                  const SizedBox(height: 12),
                  DropdownMenu<MuscleGroup>(
                    initialSelection: selectedMuscle,
                    onSelected: (v) {
                      if (v != null) setLocal(() => selectedMuscle = v);
                    },
                    dropdownMenuEntries: [
                      for (final m in MuscleGroup.values)
                        DropdownMenuEntry(value: m, label: m.label),
                    ],
                    hintText: 'Muscle group',
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(c, false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(c, true),
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );
    if (ok == true && nameController.text.trim().isNotEmpty) {
      ref.read(workoutSessionProvider.notifier).addExercise(
            nameController.text.trim(),
            selectedMuscle,
          );
    }
    nameController.dispose();
  }
}

class _RestTimerBody extends StatefulWidget {
  const _RestTimerBody({required this.initialSeconds});
  final int initialSeconds;

  @override
  State<_RestTimerBody> createState() => _RestTimerBodyState();
}

class _RestTimerBodyState extends State<_RestTimerBody> {
  late int _left;
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _left = widget.initialSeconds;
    _t = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      if (_left <= 0) {
        _t?.cancel();
        Navigator.of(context).maybePop();
        return;
      }
      setState(() => _left--);
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Rest',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Text(
              '$_left s',
              style: Theme.of(context).textTheme.displaySmall,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TextButton(
                  onPressed: () {
                    setState(() => _left = 60);
                  },
                  child: const Text('60s'),
                ),
                TextButton(
                  onPressed: () {
                    setState(() => _left = 90);
                  },
                  child: const Text('90s'),
                ),
                TextButton(
                  onPressed: () {
                    setState(() => _left = 120);
                  },
                  child: const Text('120s'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Skip'),
            ),
          ],
        ),
      ),
    );
  }
}
