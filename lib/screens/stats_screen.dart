import 'dart:ui';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../models/workout.dart';
import '../providers/workout_provider.dart';
import '../services/plateau_detector.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import '../widgets/performance_header.dart';

final selectedExerciseChartProvider = StateProvider<String?>((ref) => null);

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  List<Workout> _merge(List<Workout> remote, List<Workout> local) {
    if (local.isEmpty) return remote;
    if (remote.isEmpty) return local;
    final map = <String, Workout>{for (final w in remote) w.id: w};
    for (final w in local) {
      final existing = map[w.id];
      if (existing == null) {
        map[w.id] = w;
      } else if (!existing.completed && w.completed) {
        map[w.id] = w;
      } else if (existing.completed == w.completed &&
          w.date.isAfter(existing.date)) {
        map[w.id] = w;
      }
    }
    final list = map.values.toList()..sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(workoutsStreamProvider);
    final local = ref.watch(localWorkoutsProvider);
    final bottomPad = MediaQuery.paddingOf(context).bottom + 88;

    return Scaffold(
      backgroundColor: kPerfBackground,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PerformanceHeader(
            title: 'PERFORMANCE',
            leading: const PerformanceAvatar(),
            trailing: IconButton(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Notifications coming soon')),
                );
              },
              icon: const Icon(Icons.notifications_outlined),
              color: kPerfOnSurfaceVariant,
              tooltip: 'Notifications',
            ),
          ),
          Expanded(
            child: async.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator.adaptive()),
              error: (e, _) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Could not load analytics.\n$e',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(color: kPerfOnSurfaceVariant),
                  ),
                ),
              ),
              data: (workouts) {
                workouts = _merge(workouts, local);
                final completed =
                    workouts.where((w) => w.completed).toList(growable: false);

                final last30 =
                    completed.where((w) => w.date.isAfter(_daysAgo(30))).toList();

                final names = _exerciseNames(completed);
                final selected = ref.watch(selectedExerciseChartProvider);
                final chartExercise =
                    selected ?? (names.isNotEmpty ? names.first : null);

                final strengthSeries = chartExercise != null
                    ? _exerciseMaxWeightSeries(last30, chartExercise)
                    : const <_Point>[];

                final dailyVol = _lastNDaysVolumes(last30, days: 5);
                final prs = _computePrsWithDate(completed);
                final topPrs = prs.take(3).toList();

                return ListView(
                  padding: EdgeInsets.fromLTRB(20, 12, 20, bottomPad),
                  children: [
                    Text(
                      'Analytics',
                      style: GoogleFonts.inter(
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                        height: 1.2,
                        letterSpacing: -0.02,
                        color: kPerfOnSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Last 30 days performance metrics',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        height: 1.45,
                        color: kPerfOnSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 16),

                    _GlassCard(
                      child: _StrengthTrendCard(
                        names: names,
                        selectedExercise: chartExercise,
                        onSelected: (v) => ref
                            .read(selectedExerciseChartProvider.notifier)
                            .state = v,
                        points: strengthSeries,
                      ),
                    ),
                    const SizedBox(height: 16),

                    _GlassCard(
                      child: _WeeklyVolumeCard(points: dailyVol),
                    ),
                    const SizedBox(height: 20),

                    Row(
                      children: [
                        Text(
                          'Personal records',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2,
                            color: kPerfOnSurfaceVariant,
                          ),
                        ),
                        const Spacer(),
                        if (prs.isNotEmpty)
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).push<void>(
                                MaterialPageRoute(
                                  builder: (_) => _AllPrsScreen(entries: prs),
                                ),
                              );
                            },
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 6),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Text(
                              'View All',
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: kPerfPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          )
                        else
                          const SizedBox.shrink(),
                      ],
                    ),
                    const SizedBox(height: 10),
                    if (topPrs.isEmpty)
                      Text(
                        'Log completed sets to see PRs.',
                        style:
                            GoogleFonts.inter(color: kPerfOnSurfaceVariant),
                      )
                    else
                      ...topPrs.map((p) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _PrCard(entry: p),
                          )),

                    const SizedBox(height: 20),
                    Text(
                      'Plateau watch',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 2,
                        color: kPerfOnSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...names.take(6).map((n) {
                      final flag = looksLikePlateau(n, completed);
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: flag
                            ? _PlateauWarningCard(exerciseName: n)
                            : _PlateauOkCard(exerciseName: n),
                      );
                    }),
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
    return GlassCard(child: child);
  }
}

class _StrengthTrendCard extends StatelessWidget {
  const _StrengthTrendCard({
    required this.names,
    required this.selectedExercise,
    required this.onSelected,
    required this.points,
  });

  final List<String> names;
  final String? selectedExercise;
  final void Function(String) onSelected;
  final List<_Point> points;

  @override
  Widget build(BuildContext context) {
    final pct = _percentChange(points);
    final pctLabel =
        pct == null ? '—' : '${pct >= 0 ? '+' : ''}${pct.toStringAsFixed(1)}%';

    final current = points.isNotEmpty ? points.last.y : null;
    final goal = current != null ? (current + 10).round() : null;

    return Column(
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
                    'STRENGTH TREND',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                      color: kPerfOnSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (names.isNotEmpty)
                    DropdownMenu<String>(
                      initialSelection: selectedExercise,
                      onSelected: (v) {
                        if (v != null) onSelected(v);
                      },
                      hintText: 'Exercise',
                      dropdownMenuEntries: [
                        for (final n in names)
                          DropdownMenuEntry(value: n, label: n),
                      ],
                    )
                  else
                    Text(
                      'No lifts yet',
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: kPerfOnSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: kPerfPrimary.withValues(alpha: 0.10),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                pctLabel,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: kPerfPrimary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 140,
          child: points.length < 2
              ? Center(
                  child: Text(
                    'Need more completed sessions',
                    style: GoogleFonts.inter(color: kPerfOnSurfaceVariant),
                  ),
                )
              : _LineStrengthChart(points: points),
        ),
        const SizedBox(height: 12),
        Container(
          height: 1,
          color: Colors.white.withValues(alpha: 0.06),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _miniStat(
                label: 'Current 1RM',
                value: current != null ? current.round().toString() : '—',
                unit: 'kg',
                strong: true,
              ),
            ),
            Expanded(
              child: _miniStat(
                label: 'Goal',
                value: goal?.toString() ?? '—',
                unit: 'kg',
                strong: false,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _miniStat({
    required String label,
    required String value,
    required String unit,
    required bool strong,
  }) {
    return Column(
      children: [
        Text(
          label.toUpperCase(),
          style: GoogleFonts.inter(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: Colors.white.withValues(alpha: 0.35),
          ),
        ),
        const SizedBox(height: 4),
        RichText(
          text: TextSpan(
            style: GoogleFonts.inter(
              fontSize: 24,
              fontWeight: FontWeight.w600,
              color: strong ? kPerfOnSurface : Colors.white.withValues(alpha: 0.35),
            ),
            children: [
              TextSpan(text: value),
              TextSpan(
                text: value == '—' ? '' : unit,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: Colors.white.withValues(alpha: 0.35),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _WeeklyVolumeCard extends StatelessWidget {
  const _WeeklyVolumeCard({required this.points});
  final List<_DayVol> points;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'WEEKLY VOLUME',
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            letterSpacing: 2,
            color: kPerfOnSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 140,
          child: points.isEmpty
              ? Center(
                  child: Text(
                    'No volume yet',
                    style: GoogleFonts.inter(color: kPerfOnSurfaceVariant),
                  ),
                )
              : _VolumeBars(points: points),
        ),
      ],
    );
  }
}

class _PrCard extends StatelessWidget {
  const _PrCard({required this.entry});
  final _PrEntry entry;

  @override
  Widget build(BuildContext context) {
    final date = DateFormat.MMMd().format(entry.date);
    final icon = _iconForLift(entry.name);
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: kPerfSurfaceContainerHigh,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: kPerfPrimary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.name,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: kPerfOnSurface,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      date,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: kPerfOnSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '${entry.weight.toStringAsFixed(0)}kg',
                style: GoogleFonts.inter(
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                  color: kPerfOnSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlateauWarningCard extends StatelessWidget {
  const _PlateauWarningCard({required this.exerciseName});
  final String exerciseName;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEEC200).withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFEEC200).withValues(alpha: 0.20),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.warning, color: Color(0xFFEEC200)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exerciseName.toUpperCase(),
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFEEC200),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Top set unchanged last 3 sessions. Consider a deload or change rep ranges.',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    height: 1.4,
                    color: kPerfOnSurfaceVariant,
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

class _PlateauOkCard extends StatelessWidget {
  const _PlateauOkCard({required this.exerciseName});
  final String exerciseName;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.trending_flat, color: Colors.white.withValues(alpha: 0.35)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exerciseName.toUpperCase(),
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: kPerfOnSurface,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Progressing or not enough data.',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    height: 1.4,
                    color: kPerfOnSurfaceVariant,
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

class _DayVol {
  const _DayVol(this.label, this.volume, {this.isToday = false});
  final String label;
  final double volume;
  final bool isToday;
}

class _PrEntry {
  const _PrEntry(this.name, this.weight, this.date);
  final String name;
  final double weight;
  final DateTime date;
}

class _Point {
  const _Point(this.x, this.y);
  final double x;
  final double y;
}

DateTime _daysAgo(int days) => DateTime.now().subtract(Duration(days: days));

List<String> _exerciseNames(List<Workout> workouts) {
  final s = <String>{};
  for (final w in workouts) {
    for (final e in w.exercises) {
      s.add(e.name);
    }
  }
  final list = s.toList()..sort();
  return list;
}

List<_Point> _exerciseMaxWeightSeries(List<Workout> workouts, String name) {
  final pts = <_Point>[];
  final chronological = [...workouts]..sort((a, b) => a.date.compareTo(b.date));
  for (final w in chronological) {
    final ex = w.exercises
        .where((e) => e.name.toLowerCase() == name.toLowerCase())
        .toList();
    if (ex.isEmpty) continue;
    final done = ex.first.sets.where((s) => s.completed);
    if (done.isEmpty) continue;
    final m = done.map((s) => s.weight).reduce((a, b) => a > b ? a : b);
    pts.add(_Point(w.date.millisecondsSinceEpoch.toDouble(), m));
  }
  return pts;
}

List<_DayVol> _lastNDaysVolumes(List<Workout> workouts, {required int days}) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final vols = List<double>.filled(days, 0);
  final labels = List<String>.filled(days, '');
  for (var i = 0; i < days; i++) {
    final d = today.subtract(Duration(days: (days - 1) - i));
    labels[i] = DateFormat.E().format(d).substring(0, 3);
    for (final w in workouts) {
      final wd = DateTime(w.date.year, w.date.month, w.date.day);
      if (wd == d) {
        vols[i] += w.computedTotalVolume.toDouble();
      }
    }
  }
  return List.generate(
    days,
    (i) => _DayVol(labels[i], vols[i], isToday: i == days - 1),
  );
}

List<_PrEntry> _computePrsWithDate(List<Workout> workouts) {
  final map = <String, _PrEntry>{};
  for (final w in workouts) {
    for (final ex in w.exercises) {
      for (final s in ex.sets.where((x) => x.completed)) {
        final prev = map[ex.name];
        if (prev == null || s.weight > prev.weight) {
          map[ex.name] = _PrEntry(ex.name, s.weight, w.date);
        }
      }
    }
  }
  final list = map.values.toList()
    ..sort((a, b) => b.weight.compareTo(a.weight));
  return list;
}

double? _percentChange(List<_Point> pts) {
  if (pts.length < 2) return null;
  final first = pts.first.y;
  final last = pts.last.y;
  if (first <= 0) return null;
  return ((last - first) / first) * 100.0;
}

IconData _iconForLift(String name) {
  final n = name.toLowerCase();
  if (n.contains('deadlift')) return Icons.fitness_center;
  if (n.contains('squat')) return Icons.sports_gymnastics;
  if (n.contains('bench') || n.contains('press')) return Icons.sports_mma;
  if (n.contains('run')) return Icons.directions_run;
  return Icons.fitness_center;
}

class _VolumeBars extends StatelessWidget {
  const _VolumeBars({required this.points});
  final List<_DayVol> points;

  @override
  Widget build(BuildContext context) {
    final maxV = points.fold<double>(
      0,
      (a, b) => a > b.volume ? a : b.volume,
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final p in points)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: FractionallySizedBox(
                        heightFactor: maxV <= 0 ? 0.12 : (p.volume / maxV).clamp(0.08, 1.0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: p.isToday
                                ? kPerfPrimary
                                : Colors.white.withValues(alpha: 0.10),
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(4),
                            ),
                            boxShadow: p.isToday
                                ? [
                                    BoxShadow(
                                      color: kPerfPrimary.withValues(alpha: 0.35),
                                      blurRadius: 16,
                                    ),
                                  ]
                                : null,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    p.label.toUpperCase(),
                    style: GoogleFonts.inter(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: p.isToday ? kPerfPrimary : Colors.white.withValues(alpha: 0.30),
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _LineStrengthChart extends StatelessWidget {
  const _LineStrengthChart({required this.points});
  final List<_Point> points;

  @override
  Widget build(BuildContext context) {
    final minX = points.first.x;
    final maxX = points.last.x;
    final maxY = points.map((p) => p.y).reduce((a, b) => a > b ? a : b);

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: maxY <= 0 ? 10 : (maxY / 4).clamp(5, 50),
          getDrawingHorizontalLine: (v) => FlLine(
            color: Colors.white.withValues(alpha: 0.06),
            strokeWidth: 1,
          ),
        ),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: [for (final p in points) FlSpot(p.x, p.y)],
            isCurved: true,
            barWidth: 2.5,
            color: kPerfPrimary,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  kPerfPrimary.withValues(alpha: 0.25),
                  kPerfPrimary.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ],
        minX: minX,
        maxX: maxX,
        minY: 0,
        maxY: (maxY * 1.15).clamp(10, 10000),
      ),
    );
  }
}

class _AllPrsScreen extends StatelessWidget {
  const _AllPrsScreen({required this.entries});
  final List<_PrEntry> entries;

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      backgroundColor: kPerfBackground,
      appBar: AppBar(
        backgroundColor: kPerfHeaderBar,
        foregroundColor: kPerfOnSurface,
        title: const Text('Personal Records'),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(20, 12, 20, bottom + 24),
        children: [
          for (final e in entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _PrCard(entry: e),
            ),
        ],
      ),
    );
  }
}
