import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../models/workout.dart';
import '../providers/insights_provider.dart';
import '../providers/workout_provider.dart'
    show mainTabIndexProvider, streakCountProvider, workoutsStreamProvider;
import '../providers/workout_session_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/performance_header.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workoutsAsync = ref.watch(workoutsStreamProvider);
    final recommendation = ref.watch(recommendationProvider);
    final fatigue = ref.watch(fatigueSnapshotProvider);
    final streakAsync = ref.watch(streakCountProvider);
    final bottomPad = MediaQuery.paddingOf(context).bottom + 88;

    return Scaffold(
      backgroundColor: kPerfBackground,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PerformanceHeader(
            title: 'PERFORMANCE',
            leading: const PerformanceAvatar(size: 36),
            trailing: IconButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Notifications coming soon')),
                );
              },
              icon: const Icon(Icons.notifications_outlined),
              color: kPerfPrimary,
              tooltip: 'Notifications',
            ),
          ),
          Expanded(
            child: workoutsAsync.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator.adaptive()),
              error: (e, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Could not load workouts.\n$e',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: kPerfOnSurfaceVariant),
                  ),
                ),
              ),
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

                final weeklyHeights = _weeklyVolumeRatios(workouts);
                final volumeScore = _volumeScoreFromWorkouts(workouts);

                void quickStart() {
                  // Home should not create ad-hoc sessions. Users pick a plan in Sessions.
                  ref.read(mainTabIndexProvider.notifier).state = 4;
                }

                void openDraft() {
                  if (draftToday != null) {
                    ref
                        .read(workoutSessionProvider.notifier)
                        .loadDraft(draftToday);
                    ref.read(mainTabIndexProvider.notifier).state = 1;
                    return;
                  }
                  // No active draft: send user to plans/sessions.
                  ref.read(mainTabIndexProvider.notifier).state = 4;
                }

                return ListView(
                  padding: EdgeInsets.fromLTRB(20, 8, 20, bottomPad),
                  children: [
                    _StreakRow(streakAsync: streakAsync),
                    const SizedBox(height: 8),
                    _EliteReadinessCard(
                      readinessTitle: _readinessTitle(fatigue.recoveryScore),
                      readinessSubtitle: _readinessSubtitle(fatigue.recoveryScore),
                      onQuickStart: quickStart,
                    ),
                    const SizedBox(height: 16),
                    _CoachNoteCard(
                      headline: recommendation.headline,
                      detail: recommendation.detail,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'ACTIVE SESSION',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                        color: kPerfOnSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (draftToday != null)
                      _ActiveSessionCard(
                        title: draftToday.exercises.isNotEmpty
                            ? draftToday.exercises.first.name
                            : 'Workout',
                        subtitle:
                            '${draftToday.exercises.length} Exercises • Est. ${_estimateMinutes(draftToday)}m',
                        showDraftBadge: true,
                        onResume: openDraft,
                      )
                    else
                      _NoActiveSessionCard(onChoosePlan: openDraft),
                    const SizedBox(height: 20),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _WeeklyBarsCard(heights: weeklyHeights),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _VolumeScoreCard(score: volumeScore),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _LastSessionCard(lastCompleted: lastCompleted),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  static String _readinessTitle(double recoveryScore) {
    if (recoveryScore >= 75) return 'Elite Readiness';
    if (recoveryScore >= 50) return 'Solid Readiness';
    if (recoveryScore >= 30) return 'Caution';
    return 'Recovery Focus';
  }

  static String _readinessSubtitle(double recoveryScore) {
    if (recoveryScore >= 75) {
      return 'System analysis complete. Biometrics optimal for intensity.';
    }
    if (recoveryScore >= 50) {
      return 'Good capacity today — progress main lifts with intent.';
    }
    return 'Prioritize movement quality and lighter loads until recovery improves.';
  }

  static int _estimateMinutes(Workout w) {
    if (w.exercises.isEmpty) return 55;
    return (w.exercises.length * 12).clamp(25, 120);
  }
}

class _StreakRow extends StatelessWidget {
  const _StreakRow({required this.streakAsync});

  final AsyncValue<int> streakAsync;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: kPerfSurfaceContainerHigh,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.local_fire_department,
                  size: 18, color: kPerfPrimary),
              const SizedBox(width: 6),
              streakAsync.when(
                data: (n) => Text(
                  '$n DAY STREAK',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: kPerfPrimary,
                  ),
                ),
                loading: () => SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: kPerfPrimary.withValues(alpha: 0.7),
                  ),
                ),
                error: (_, _) => Text(
                  '— STREAK',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: kPerfPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _GlassCard extends StatelessWidget {
  const _GlassCard({
    required this.child,
    this.padding = const EdgeInsets.all(20),
    this.leftAccent = false,
  });

  final Widget child;
  final EdgeInsets padding;
  final bool leftAccent;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: padding,
      borderRadius: 12,
      leftAccent: leftAccent,
      child: child,
    );
  }
}

class _EliteReadinessCard extends StatelessWidget {
  const _EliteReadinessCard({
    required this.readinessTitle,
    required this.readinessSubtitle,
    required this.onQuickStart,
  });

  final String readinessTitle;
  final String readinessSubtitle;
  final VoidCallback onQuickStart;

  @override
  Widget build(BuildContext context) {
    return _GlassCard(
      padding: const EdgeInsets.all(20),
      child: Stack(
        children: [
          Positioned(
            top: 0,
            right: 0,
            child: Opacity(
              opacity: 0.2,
              child: Icon(Icons.bolt, size: 80, color: Colors.grey.shade600),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                readinessTitle,
                style: GoogleFonts.inter(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: kPerfOnSurface,
                ),
              ),
              const SizedBox(height: 6),
              SizedBox(
                width: 220,
                child: Text(
                  readinessSubtitle,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    height: 1.4,
                    color: kPerfOnSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: onQuickStart,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('QUICK START', style: GoogleFonts.inter()),
                      const SizedBox(width: 8),
                      const Icon(Icons.play_arrow, size: 22),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CoachNoteCard extends StatelessWidget {
  const _CoachNoteCard({
    required this.headline,
    required this.detail,
  });

  final String headline;
  final String detail;

  @override
  Widget build(BuildContext context) {
    return _GlassCard(
      leftAccent: true,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.psychology_outlined, color: kPerfPrimary, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'COACH NOTE',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: kPerfPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '$headline — $detail',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    height: 1.45,
                    color: kPerfOnSurface,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveSessionCard extends StatelessWidget {
  const _ActiveSessionCard({
    required this.title,
    required this.subtitle,
    required this.showDraftBadge,
    required this.onResume,
  });

  final String title;
  final String subtitle;
  final bool showDraftBadge;
  final VoidCallback onResume;

  @override
  Widget build(BuildContext context) {
    return _GlassCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            height: 128,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  kPerfSessionHeroUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0xFF1D2116), Color(0xFF11150A)],
                      ),
                    ),
                    child: const Icon(Icons.fitness_center,
                        size: 48, color: kPerfOnSurfaceVariant),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        kPerfBackground.withValues(alpha: 0.95),
                      ],
                    ),
                  ),
                ),
                if (showDraftBadge)
                  Positioned(
                    left: 16,
                    bottom: 12,
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: kPerfPrimary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          "TODAY'S DRAFT",
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: kPerfOnSurface,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.inter(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: kPerfOnSurface,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: kPerfOnSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onResume,
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: kPerfPrimary, width: 1.5),
                      ),
                      child: const Icon(Icons.play_arrow,
                          color: kPerfPrimary, size: 28),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NoActiveSessionCard extends StatelessWidget {
  const _NoActiveSessionCard({required this.onChoosePlan});

  final VoidCallback onChoosePlan;

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: kPerfPrimary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.bookmark_outline,
              color: kPerfPrimary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'No active session',
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: kPerfOnSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Pick an existing plan to start training.',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    height: 1.35,
                    color: kPerfOnSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          OutlinedButton(
            onPressed: onChoosePlan,
            style: OutlinedButton.styleFrom(
              foregroundColor: kPerfPrimary,
              side: BorderSide(color: kPerfPrimary.withValues(alpha: 0.5)),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text('Choose plan', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

class _WeeklyBarsCard extends StatelessWidget {
  const _WeeklyBarsCard({required this.heights});

  final List<double> heights;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final start = DateTime(today.year, today.month, today.day)
        .subtract(const Duration(days: 6));
    final labels = List.generate(7, (i) {
      final d = start.add(Duration(days: i));
      return DateFormat.E().format(d).substring(0, 1).toUpperCase();
    });

    return _GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'WEEKLY',
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
              color: kPerfOnSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 80,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (i) {
                final h = heights[i].clamp(0.08, 1.0);
                final vol = heights[i];
                final highlight =
                    vol >= (heights.reduce((a, b) => a > b ? a : b) * 0.85);
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: FractionallySizedBox(
                      heightFactor: h,
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        decoration: BoxDecoration(
                          color: highlight
                              ? kPerfPrimary
                              : Colors.white.withValues(alpha: 0.12),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(4),
                          ),
                          border: i == 6
                              ? Border.all(
                                  color: Colors.white.withValues(alpha: 0.15),
                                  style: BorderStyle.solid,
                                )
                              : null,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (i) {
              final vol = heights[i];
              final highlight =
                  vol >= (heights.reduce((a, b) => a > b ? a : b) * 0.85);
              return Text(
                labels[i],
                style: GoogleFonts.inter(
                  fontSize: 8,
                  fontWeight: FontWeight.w700,
                  color: highlight ? kPerfPrimary : kPerfOnSurfaceVariant,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }
}

class _VolumeScoreCard extends StatelessWidget {
  const _VolumeScoreCard({required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    return _GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'LATEST',
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 1,
                color: kPerfOnSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$score',
            style: GoogleFonts.inter(
              fontSize: 48,
              fontWeight: FontWeight.w800,
              height: 1.1,
              letterSpacing: -1.6,
              color: kPerfOnSurface,
            ),
          ),
          Text(
            'VOLUME SCORE',
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: kPerfPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _LastSessionCard extends StatelessWidget {
  const _LastSessionCard({required this.lastCompleted});

  final Workout? lastCompleted;

  @override
  Widget build(BuildContext context) {
    final dl = _deadliftMax(lastCompleted);
    final sets = lastCompleted?.exercises.fold<int>(
      0,
      (a, e) => a + e.sets.length,
    );

    final ago = lastCompleted == null
        ? '—'
        : _formatAgo(lastCompleted!.date);

    return _GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.history, color: kPerfOnSurfaceVariant, size: 20),
              const SizedBox(width: 8),
              Text(
                'LAST SESSION',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: kPerfOnSurfaceVariant,
                ),
              ),
              const Spacer(),
              Text(
                ago,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: kPerfOnSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          _LastSessionRow(
            label: 'Deadlift Max',
            valueWidget: dl != null
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        dl.toStringAsFixed(0),
                        style: GoogleFonts.inter(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: kPerfPrimary,
                        ),
                      ),
                      Text(
                        ' kg',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: kPerfPrimary,
                        ),
                      ),
                    ],
                  )
                : Text(
                    '— kg',
                    style: GoogleFonts.inter(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: kPerfOnSurfaceVariant,
                    ),
                  ),
          ),
          Divider(color: Colors.white.withValues(alpha: 0.06), height: 24),
          _LastSessionRow(
            label: 'Total Sets',
            valueWidget: Text(
              sets != null ? '$sets' : '—',
              style: GoogleFonts.inter(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: kPerfOnSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  double? _deadliftMax(Workout? w) {
    if (w == null) return null;
    double maxW = 0;
    var found = false;
    for (final e in w.exercises) {
      if (!e.name.toLowerCase().contains('deadlift')) continue;
      for (final s in e.sets.where((x) => x.completed)) {
        found = true;
        if (s.weight > maxW) maxW = s.weight;
      }
    }
    if (!found) return null;
    return maxW;
  }

  String _formatAgo(DateTime d) {
    final diff = DateTime.now().difference(d);
    if (diff.inHours < 48) return '${diff.inHours.clamp(1, 47)}h ago';
    return '${diff.inDays}d ago';
  }
}

class _LastSessionRow extends StatelessWidget {
  const _LastSessionRow({
    required this.label,
    required this.valueWidget,
  });

  final String label;
  final Widget valueWidget;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: kPerfOnSurface,
            ),
          ),
        ),
        valueWidget,
      ],
    );
  }
}

/// Last 7 days including today; normalized bar heights.
/// Maps recent weekly volume to a 1–100 display score (placeholder-friendly).
int _volumeScoreFromWorkouts(List<Workout> workouts) {
  final start = DateTime.now().subtract(const Duration(days: 7));
  var vol = 0;
  for (final w in workouts) {
    if (w.completed && w.date.isAfter(start)) {
      vol += w.computedTotalVolume;
    }
  }
  if (vol <= 0) return 92;
  return (vol / 120).clamp(1, 100).round();
}

List<double> _weeklyVolumeRatios(List<Workout> workouts) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final vols = List<double>.filled(7, 0);
  for (var i = 0; i < 7; i++) {
    final day = today.subtract(Duration(days: 6 - i));
    for (final w in workouts) {
      if (!w.completed) continue;
      final wd = DateTime(w.date.year, w.date.month, w.date.day);
      if (wd == day) {
        vols[i] += w.computedTotalVolume.toDouble();
      }
    }
  }
  final maxV = vols.fold<double>(0, (a, b) => a > b ? a : b);
  if (maxV <= 0) {
    return const [0.35, 0.45, 0.55, 0.4, 0.65, 0.3, 0.15];
  }
  return vols.map((v) => v / maxV).toList();
}
