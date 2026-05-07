import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../data/leg_day_main_workout.dart';
import '../models/workout.dart';
import '../providers/workout_provider.dart';
import '../providers/workout_session_provider.dart';
import 'workout_plan_detail_screen.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/performance_header.dart';

/// Saved drafts and entry point for a blank custom workout session.
class SessionsScreen extends ConsumerWidget {
  const SessionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(workoutsStreamProvider);
    final bottomPad = MediaQuery.paddingOf(context).bottom + 88;

    return Scaffold(
      backgroundColor: kPerfBackground,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const PerformanceHeader(
            title: 'Saved & custom',
            leading: Icon(Icons.bookmark_outline, color: kPerfPrimary, size: 26),
          ),
          Expanded(
            child: async.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator.adaptive()),
              error: (e, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Could not load sessions.\n$e',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: kPerfOnSurfaceVariant),
                  ),
                ),
              ),
              data: (workouts) {
                final drafts = workouts.where((w) => !w.completed).toList()
                  ..sort((a, b) => b.date.compareTo(a.date));

                return ListView(
                  padding: EdgeInsets.fromLTRB(20, 8, 20, bottomPad),
                  children: [
                    Text(
                      'CUSTOM SESSION',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                        color: kPerfOnSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _GlassCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Build your own',
                            style: GoogleFonts.inter(
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                              color: kPerfOnSurface,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Start empty and add exercises as you go — full control over lifts and sets.',
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              height: 1.4,
                              color: kPerfOnSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: () {
                                ref
                                    .read(workoutSessionProvider.notifier)
                                    .beginDraft();
                                ref.read(mainTabIndexProvider.notifier).state =
                                    1;
                              },
                              icon: const Icon(Icons.add),
                              label: const Text('Start custom session'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      'GUIDED PLANS',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                        color: kPerfOnSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _GlassCard(
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            Navigator.of(context).push<void>(
                              MaterialPageRoute<void>(
                                builder: (_) => const WorkoutPlanDetailScreen(),
                              ),
                            );
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('🏋️ ', style: TextStyle(fontSize: 22)),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Main Workout',
                                            style: GoogleFonts.inter(
                                              fontSize: 20,
                                              fontWeight: FontWeight.w600,
                                              color: kPerfOnSurface,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            kLegDayMainWorkout.listTitle,
                                            style: GoogleFonts.inter(
                                              fontSize: 13,
                                              height: 1.35,
                                              color: kPerfOnSurfaceVariant,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Icon(
                                      Icons.chevron_right,
                                      color: kPerfOnSurfaceVariant,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  '${kLegDayMainWorkout.flatExercises.length} exercises · optional finisher',
                                  style: GoogleFonts.inter(
                                    fontSize: 12,
                                    color: kPerfPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    Text(
                      'SAVED DRAFTS',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                        color: kPerfOnSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (drafts.isEmpty)
                      Text(
                        'No saved drafts yet. In-progress workouts sync here so you can resume later.',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          height: 1.45,
                          color: kPerfOnSurfaceVariant,
                        ),
                      )
                    else
                      ...drafts.map(
                        (w) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _DraftTile(
                            workout: w,
                            onOpen: () {
                              ref
                                  .read(workoutSessionProvider.notifier)
                                  .loadDraft(w);
                              ref.read(mainTabIndexProvider.notifier).state =
                                  1;
                            },
                            onDelete: () async {
                              await ref
                                  .read(workoutRepositoryProvider)
                                  .deleteWorkout(w.id);
                            },
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  const _GlassCard({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(20),
      borderRadius: 12,
      child: child,
    );
  }
}

class _DraftTile extends StatelessWidget {
  const _DraftTile({
    required this.workout,
    required this.onOpen,
    required this.onDelete,
  });

  final Workout workout;
  final VoidCallback onOpen;
  final Future<void> Function() onDelete;

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat.MMMd().format(workout.date);
    final title = workout.exercises.isEmpty
        ? 'Leg Day'
        : workout.exercises.first.name;
    final sub =
        '${workout.exercises.length} exercise${workout.exercises.length == 1 ? '' : 's'} · $fmt';

    return _GlassCard(
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: onOpen,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.inter(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: kPerfOnSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      sub,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: kPerfOnSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Delete draft',
            onPressed: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (c) => AlertDialog(
                  title: const Text('Delete draft?'),
                  content: const Text(
                    'This removes the saved session from the cloud for this device.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(c, false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(c, true),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              );
              if (ok == true && context.mounted) await onDelete();
            },
            icon: const Icon(Icons.delete_outline),
            color: kPerfOnSurfaceVariant,
          ),
          IconButton(
            tooltip: 'Continue',
            onPressed: onOpen,
            icon: const Icon(Icons.play_arrow),
            color: kPerfPrimary,
          ),
        ],
      ),
    );
  }
}
