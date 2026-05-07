import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../models/workout.dart';
import '../providers/insights_provider.dart';
import '../providers/workout_provider.dart'
    show mainTabIndexProvider, streakCountProvider, workoutsStreamProvider;
import '../providers/workout_session_provider.dart';
import '../widgets/recovery_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workoutsAsync = ref.watch(workoutsStreamProvider);
    final recommendation = ref.watch(recommendationProvider);
    final weekly = ref.watch(weeklySummaryProvider);
    final streakAsync = ref.watch(streakCountProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Train')),
      body: workoutsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (workouts) {
          final today = DateTime.now();
          Workout? draftToday;
          Workout? lastCompleted;
          for (final w in workouts) {
            if (!w.completed && _isSameDay(w.date, today)) {
              draftToday = w;
              break;
            }
          }
          for (final w in workouts) {
            if (w.completed) {
              lastCompleted = w;
              break;
            }
          }
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              FilledButton.icon(
                onPressed: () {
                  ref.read(workoutSessionProvider.notifier).beginDraft();
                  ref.read(mainTabIndexProvider.notifier).state = 1;
                },
                icon: const Icon(Icons.play_arrow),
                label: const Text('Quick start'),
              ),
              const SizedBox(height: 20),
              Text("Today's session", style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              if (draftToday != null)
                Card(
                  child: ListTile(
                    title: const Text('In progress'),
                    subtitle: Text(
                      '${draftToday.exercises.length} exercises · draft',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      ref
                          .read(workoutSessionProvider.notifier)
                          .loadDraft(draftToday!);
                      ref.read(mainTabIndexProvider.notifier).state = 1;
                    },
                  ),
                )
              else
                const Text('No active workout for today. Start when you are ready.'),
              const SizedBox(height: 20),
              Text('Coach note', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              RecoveryInsightCard(
                headline: recommendation.headline,
                detail: recommendation.detail,
                severity: recommendation.severity,
              ),
              const SizedBox(height: 8),
              Text(weekly, style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 20),
              Text('Last workout', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              if (lastCompleted != null)
                Card(
                  child: ListTile(
                    title: Text(
                      DateFormat.MMMd().add_jm().format(lastCompleted.date),
                    ),
                    subtitle: Text(
                      '${lastCompleted.exercises.length} exercises · '
                      '${lastCompleted.computedTotalVolume} kg volume',
                    ),
                  ),
                )
              else
                const Text('Complete a session to see history here.'),
              const SizedBox(height: 20),
              Row(
                children: [
                  Text('Streak', style: Theme.of(context).textTheme.titleLarge),
                  const Spacer(),
                  streakAsync.when(
                    data: (n) => Text(
                      '$n days',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    loading: () => const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    error: (_, _) => const Text('—'),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}
