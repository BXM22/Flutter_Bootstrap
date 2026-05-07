import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/muscle_group.dart';
import '../models/workout.dart';
import '../providers/insights_provider.dart';
import '../services/recommendation_engine.dart';
import '../providers/workout_provider.dart';
import '../providers/workout_session_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/exercise_card.dart';
import '../widgets/performance_header.dart';

class WorkoutScreen extends ConsumerStatefulWidget {
  const WorkoutScreen({super.key});

  @override
  ConsumerState<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends ConsumerState<WorkoutScreen> {
  Timer? _clockTimer;
  Timer? _restTimer;
  int? _restLeft;

  @override
  void initState() {
    super.initState();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _cancelRestTimer();
    super.dispose();
  }

  void _cancelRestTimer() {
    _restTimer?.cancel();
    _restTimer = null;
  }

  void _startRest(int seconds) {
    _cancelRestTimer();
    setState(() => _restLeft = seconds);
    _restTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final left = _restLeft;
      if (left == null || left <= 1) {
        _cancelRestTimer();
        setState(() => _restLeft = null);
        return;
      }
      setState(() => _restLeft = left - 1);
    });
  }

  void _skipRest() {
    _cancelRestTimer();
    setState(() => _restLeft = null);
  }

  static String _sessionTitle(Workout w) {
    if (w.exercises.isEmpty) return 'Leg Day';
    final first = w.exercises.first.name;
    if (w.exercises.length == 1) return first;
    return '$first +${w.exercises.length - 1}';
  }

  static String _formatElapsed(DateTime started) {
    final d = DateTime.now().difference(started);
    final m = d.inMinutes;
    final s = d.inSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  static int _estimateKcal(Workout session, Duration elapsed) {
    final vol = session.computedTotalVolume;
    final minutes = elapsed.inMinutes.clamp(0, 600);
    return (minutes * 5 + vol * 0.025).round().clamp(40, 9999);
  }

  Future<void> _finish(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: kPerfSurfaceContainer,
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
      _skipRest();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Workout saved')),
        );
      }
    }
  }

  Future<void> _showAddExercise(BuildContext context, WidgetRef ref) async {
    final result = await showDialog<_AddExerciseResult>(
      context: context,
      builder: (c) {
        return const _AddExerciseDialog();
      },
    );

    final name = result?.name.trim();
    if (name != null && name.isNotEmpty) {
      ref
          .read(workoutSessionProvider.notifier)
          .addExercise(name, result!.muscle);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<Workout?>(workoutSessionProvider, (_, next) {
      if (next == null && _restLeft != null) {
        _cancelRestTimer();
        setState(() => _restLeft = null);
      }
    });

    final session = ref.watch(workoutSessionProvider);
    final history = ref.watch(workoutsStreamProvider).valueOrNull ?? const [];
    final progression = ref.watch(progressionEngineProvider);
    final bottomPad =
        MediaQuery.paddingOf(context).bottom + kBottomNavigationBarHeight + 24;

    return Scaffold(
      backgroundColor: kPerfBackground,
      body: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _WorkoutTopBar(
                showFinish: session != null,
                onFinish: session != null
                    ? () => _finish(context, ref)
                    : null,
              ),
              Expanded(
                child: session == null
                    ? _EmptySession(
                        onStart: () {
                          ref.read(workoutSessionProvider.notifier).beginDraft();
                        },
                      )
                    : _ActiveSessionBody(
                        session: session,
                        history: history,
                        progression: progression,
                        bottomPad: bottomPad,
                        onAddExercise: () => _showAddExercise(context, ref),
                        onRest: () => _startRest(90),
                      ),
              ),
            ],
          ),
          if (session != null && _restLeft != null)
            Positioned(
              left: 16,
              right: 16,
              bottom: MediaQuery.paddingOf(context).bottom + 72,
              child: Center(
                child: _FloatingRestTimer(
                  secondsLeft: _restLeft!,
                  onSkip: _skipRest,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _WorkoutTopBar extends StatelessWidget {
  const _WorkoutTopBar({
    required this.showFinish,
    this.onFinish,
  });

  final bool showFinish;
  final VoidCallback? onFinish;

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: EdgeInsets.fromLTRB(20, top + 8, 12, 12),
          decoration: BoxDecoration(
            color: kPerfHeaderBar,
            border: Border(
              bottom: BorderSide(color: Colors.white.withValues(alpha: 0.1)),
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: kPerfPrimary.withValues(alpha: 0.3)),
                ),
                clipBehavior: Clip.antiAlias,
                child: const PerformanceAvatar(),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'PERFORMANCE',
                  style: GoogleFonts.inter(
                    fontSize: 20,
                    fontStyle: FontStyle.italic,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -0.5,
                    color: const Color(0xFFA3E635),
                  ),
                ),
              ),
              if (showFinish && onFinish != null)
                FilledButton(
                  onPressed: onFinish,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'Finish',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AddExerciseResult {
  const _AddExerciseResult({
    required this.name,
    required this.muscle,
  });

  final String name;
  final MuscleGroup muscle;
}

class _AddExerciseDialog extends StatefulWidget {
  const _AddExerciseDialog();

  @override
  State<_AddExerciseDialog> createState() => _AddExerciseDialogState();
}

class _AddExerciseDialogState extends State<_AddExerciseDialog> {
  late final TextEditingController _nameController;
  MuscleGroup _muscle = MuscleGroup.chest;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: kPerfSurfaceContainer,
      title: const Text('Add exercise'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Name',
            ),
            textCapitalization: TextCapitalization.words,
            autofocus: true,
          ),
          const SizedBox(height: 12),
          DropdownMenu<MuscleGroup>(
            initialSelection: _muscle,
            onSelected: (v) {
              if (v == null) return;
              setState(() => _muscle = v);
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
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            Navigator.pop(
              context,
              _AddExerciseResult(
                name: _nameController.text,
                muscle: _muscle,
              ),
            );
          },
          child: const Text('Add'),
        ),
      ],
    );
  }
}

class _EmptySession extends StatelessWidget {
  const _EmptySession({required this.onStart});

  final VoidCallback onStart;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              padding: const EdgeInsets.all(28),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Ready when you are',
                    style: GoogleFonts.inter(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: kPerfOnSurface,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Start a session to log sets, follow suggestions, and track volume.',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      height: 1.45,
                      color: kPerfOnSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: onStart,
                    icon: const Icon(Icons.add),
                    label: const Text('Start new workout'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActiveSessionBody extends ConsumerWidget {
  const _ActiveSessionBody({
    required this.session,
    required this.history,
    required this.progression,
    required this.bottomPad,
    required this.onAddExercise,
    required this.onRest,
  });

  final Workout session;
  final List<Workout> history;
  final ProgressionEngine progression;
  final double bottomPad;
  final VoidCallback onAddExercise;
  final VoidCallback onRest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final elapsed = DateTime.now().difference(session.date);
    final title = _WorkoutScreenState._sessionTitle(session);
    final kcal = _WorkoutScreenState._estimateKcal(session, elapsed);

    return ListView(
      padding: EdgeInsets.fromLTRB(20, 8, 20, bottomPad),
      children: [
        Text(
          'CURRENT SESSION',
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
            color: kPerfPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 30,
            fontWeight: FontWeight.w700,
            height: 1.2,
            letterSpacing: -0.02,
            color: kPerfOnSurface,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Icon(Icons.schedule, size: 16, color: kPerfOnSurfaceVariant),
            const SizedBox(width: 4),
            Text(
              _WorkoutScreenState._formatElapsed(session.date),
              style: GoogleFonts.inter(
                fontSize: 12,
                color: kPerfOnSurfaceVariant,
              ),
            ),
            const SizedBox(width: 16),
            Icon(Icons.local_fire_department,
                size: 16, color: kPerfOnSurfaceVariant),
            const SizedBox(width: 4),
            Text(
              '$kcal kcal',
              style: GoogleFonts.inter(
                fontSize: 12,
                color: kPerfOnSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        for (var i = 0; i < session.exercises.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: ExerciseCard(
              exercise: session.exercises[i],
              exerciseIndex: i,
              suggestedNextWeight: progression.suggestNextWeight(
                session.exercises[i].name,
                history,
              ),
              previousMaxKg: progression.previousMaxKg(
                session.exercises[i].name,
                history,
              ),
              previousVolumeKg: progression.previousSessionVolumeKg(
                session.exercises[i].name,
                history,
              ),
              onAddSet: () {
                ref.read(workoutSessionProvider.notifier).addSet(i);
              },
              onRemoveExercise: () {
                ref.read(workoutSessionProvider.notifier).removeExercise(i);
              },
              onSetChanged: (si, s) {
                ref.read(workoutSessionProvider.notifier).updateSet(i, si, s);
              },
              onRemoveSet: (si) {
                ref.read(workoutSessionProvider.notifier).removeSet(i, si);
              },
              onRestPressed: onRest,
            ),
          ),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onAddExercise,
            borderRadius: BorderRadius.circular(16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: kPerfPrimary.withValues(alpha: 0.1),
                        ),
                        child: const Icon(Icons.add, color: kPerfPrimary, size: 28),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'ADD EXERCISE',
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 2,
                          color: kPerfOnSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FloatingRestTimer extends StatelessWidget {
  const _FloatingRestTimer({
    required this.secondsLeft,
    required this.onSkip,
  });

  final int secondsLeft;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final m = secondsLeft ~/ 60;
    final s = secondsLeft % 60;
    final label =
        '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';

    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          decoration: BoxDecoration(
            color: const Color(0xE6121212),
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: kPerfPrimary.withValues(alpha: 0.3)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.6),
                blurRadius: 32,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.timer, color: kPerfPrimary),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'REST TIMER',
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                      color: kPerfPrimary,
                    ),
                  ),
                  Text(
                    label,
                    style: GoogleFonts.inter(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      height: 1,
                      color: kPerfOnSurface,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 12),
              Container(
                width: 1,
                height: 32,
                color: Colors.white.withValues(alpha: 0.1),
              ),
              IconButton(
                onPressed: onSkip,
                icon: Icon(Icons.skip_next, color: kPerfOnSurfaceVariant),
                tooltip: 'Skip',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
