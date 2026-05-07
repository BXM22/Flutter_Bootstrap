import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../models/exercise.dart';
import '../models/workout_set.dart';
import '../theme/app_theme.dart';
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
    this.previousMaxKg,
    this.previousVolumeKg,
    this.onRestPressed,
  });

  final Exercise exercise;
  final int exerciseIndex;
  final VoidCallback onAddSet;
  final VoidCallback onRemoveExercise;
  final void Function(int setIndex, WorkoutSet set) onSetChanged;
  final void Function(int setIndex) onRemoveSet;
  final double? suggestedNextWeight;
  final double? previousMaxKg;
  final double? previousVolumeKg;
  final VoidCallback? onRestPressed;

  static const _bentoRadius = 8.0;
  static const _cardRadius = 12.0;

  int? _firstIncompleteIndex(Exercise ex) {
    for (var i = 0; i < ex.sets.length; i++) {
      if (!ex.sets[i].completed) return i;
    }
    return null;
  }

  SetRowVisual _visualFor(Exercise ex, int i) {
    final s = ex.sets[i];
    if (s.completed) return SetRowVisual.completed;
    final fi = _firstIncompleteIndex(ex);
    if (fi == i) return SetRowVisual.active;
    return SetRowVisual.upcoming;
  }

  @override
  Widget build(BuildContext context) {
    final volFmt = NumberFormat('#,###', 'en_US');
    final prevMax = previousMaxKg;
    final prevVol = previousVolumeKg;

    return ClipRRect(
      borderRadius: BorderRadius.circular(_cardRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(_cardRadius),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          exercise.name,
                          style: GoogleFonts.inter(
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                            height: 1.3,
                            color: kPerfOnSurface,
                          ),
                        ),
                        if (suggestedNextWeight != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Suggested: ${_fmtKg(suggestedNextWeight!)} kg',
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: kPerfPrimary,
                              letterSpacing: 1.2,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  PopupMenuButton<String>(
                    icon: Icon(Icons.more_vert, color: kPerfOnSurfaceVariant),
                    color: kPerfSurfaceContainer,
                    onSelected: (v) {
                      if (v == 'rest') onRestPressed?.call();
                      if (v == 'remove') onRemoveExercise();
                    },
                    itemBuilder: (c) => [
                      PopupMenuItem(
                        value: 'rest',
                        child: ListTile(
                          leading: const Icon(Icons.timer_outlined,
                              color: kPerfOnSurface),
                          title: const Text('Rest timer'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                      PopupMenuItem(
                        value: 'remove',
                        child: ListTile(
                          leading: const Icon(Icons.delete_outline,
                              color: kPerfOnSurface),
                          title: const Text('Remove exercise'),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _bentoCell(
                      label: 'Previous max',
                      value: prevMax != null ? _fmtKg(prevMax) : '—',
                      unit: 'kg',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _bentoCell(
                      label: 'Volume',
                      value: prevVol != null ? volFmt.format(prevVol.round()) : '—',
                      unit: 'kg',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  SizedBox(
                    width: 32,
                    child: Text(
                      'Set',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: kPerfOnSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'kg',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: kPerfOnSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Reps',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: kPerfOnSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(width: 52),
                ],
              ),
              const SizedBox(height: 8),
              for (var i = 0; i < exercise.sets.length; i++)
                SetTile(
                  key: ValueKey(
                      '${exercise.name}-$exerciseIndex-$i-${exercise.sets[i].hashCode}'),
                  index: i,
                  set: exercise.sets[i],
                  visual: _visualFor(exercise, i),
                  placeholderWeight: _visualFor(exercise, i) == SetRowVisual.active
                      ? suggestedNextWeight
                      : null,
                  onChanged: (s) => onSetChanged(i, s),
                  onDelete: exercise.sets.length > 1
                      ? () => onRemoveSet(i)
                      : null,
                ),
              const SizedBox(height: 8),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onAddSet,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: kPerfSurfaceVariant,
                        style: BorderStyle.solid,
                      ),
                    ),
                    child: Text(
                      '+ Add set',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2,
                        color: kPerfOnSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _fmtKg(double w) {
    if (w == w.roundToDouble()) return w.toStringAsFixed(0);
    return w.toStringAsFixed(1);
  }

  Widget _bentoCell({
    required String label,
    required String value,
    required String unit,
  }) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFF191D12),
        borderRadius: BorderRadius.circular(_bentoRadius),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: kPerfOnSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: GoogleFonts.inter(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                  color: kPerfOnSurface,
                ),
              ),
              if (value != '—') ...[
                const SizedBox(width: 4),
                Text(
                  unit,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: kPerfOnSurfaceVariant,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
