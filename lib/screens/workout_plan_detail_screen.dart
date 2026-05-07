import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../data/leg_day_main_workout.dart';
import '../models/workout_plan.dart';
import '../providers/workout_provider.dart';
import '../providers/workout_session_provider.dart';
import '../theme/app_theme.dart';

/// Full readout of a [WorkoutPlan] with a primary action to load the session.
class WorkoutPlanDetailScreen extends ConsumerWidget {
  const WorkoutPlanDetailScreen({
    super.key,
    this.plan = kLegDayMainWorkout,
  });

  final WorkoutPlan plan;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bottomSafe = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: kPerfBackground,
      appBar: AppBar(
        backgroundColor: kPerfHeaderBar,
        foregroundColor: kPerfOnSurface,
        elevation: 0,
        title: Text(
          plan.listTitle,
          style: GoogleFonts.inter(
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              children: [
                Text(
                  plan.description,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    height: 1.45,
                    color: kPerfOnSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 20),
                for (final section in plan.sections) ...[
                  Text(
                    section.title,
                    style: GoogleFonts.inter(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: kPerfPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final ex in section.exercises)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _PlanExerciseCard(exercise: ex),
                    ),
                  const SizedBox(height: 8),
                ],
              ],
            ),
          ),
          ClipRect(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                padding: EdgeInsets.fromLTRB(20, 12, 20, bottomSafe + 16),
                decoration: BoxDecoration(
                  color: kPerfHeaderBar,
                  border: Border(
                    top: BorderSide(color: Colors.white.withValues(alpha: 0.08)),
                  ),
                ),
                child: FilledButton(
                  onPressed: () {
                    ref.read(workoutSessionProvider.notifier).beginFromPlan(plan);
                    ref.read(mainTabIndexProvider.notifier).state = 1;
                    Navigator.of(context).pop();
                  },
                  child: Text(
                    'Start this workout',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanExerciseCard extends StatelessWidget {
  const _PlanExerciseCard({required this.exercise});

  final WorkoutPlanExercise exercise;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    exercise.leadingSymbol,
                    style: const TextStyle(fontSize: 20),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      exercise.cardHeading,
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: kPerfOnSurface,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                exercise.logName,
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: kPerfOnSurfaceVariant,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                exercise.prescription,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: kPerfOnSurface,
                ),
              ),
              if (exercise.focusLines.isNotEmpty) ...[
                const SizedBox(height: 12),
                Text(
                  'Focus:',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1,
                    color: kPerfOnSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 6),
                for (final line in exercise.focusLines)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '• ',
                          style: GoogleFonts.inter(color: kPerfPrimary),
                        ),
                        Expanded(
                          child: Text(
                            line,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              height: 1.4,
                              color: kPerfOnSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
              if (exercise.movementCue != null) ...[
                const SizedBox(height: 10),
                Text(
                  exercise.movementCue!,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    height: 1.4,
                    color: kPerfOnSurfaceVariant,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
              if (exercise.optionalHint != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Optional: ${exercise.optionalHint!}',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    height: 1.4,
                    color: kPerfOnSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
