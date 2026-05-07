import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../models/workout.dart';
import '../providers/workout_provider.dart';
import '../services/plateau_detector.dart';

final selectedExerciseChartProvider = StateProvider<String?>((ref) => null);

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(workoutsStreamProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Stats')),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('$e')),
        data: (workouts) {
          final completed =
              workouts.where((w) => w.completed).toList(growable: false);
          final prs = _computePrs(completed);
          final volumeSeries = _weeklyVolume(completed);
          final names = _exerciseNames(completed);
          final selected = ref.watch(selectedExerciseChartProvider);
          final chartExercise = selected ?? (names.isNotEmpty ? names.first : null);
          final strengthSeries =
              chartExercise != null ? _exerciseMaxWeightSeries(completed, chartExercise) : <_Point>[];

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Personal records (max kg)',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              ...prs.entries.map(
                (e) => ListTile(
                  title: Text(e.key),
                  trailing: Text('${e.value.toStringAsFixed(1)} kg'),
                ),
              ),
              if (prs.isEmpty) const Text('Log completed sets to see PRs.'),
              const SizedBox(height: 24),
              Text('Volume trend', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 12),
              SizedBox(
                height: 220,
                child: volumeSeries.isEmpty
                    ? const Center(child: Text('No volume yet'))
                    : _VolumeChart(points: volumeSeries),
              ),
              const SizedBox(height: 24),
              Text('Strength (selected lift)',
                  style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              if (names.isNotEmpty)
                DropdownMenu<String>(
                  initialSelection: chartExercise,
                  onSelected: (v) {
                    if (v != null) {
                      ref.read(selectedExerciseChartProvider.notifier).state =
                          v;
                    }
                  },
                  hintText: 'Exercise',
                  dropdownMenuEntries: [
                    for (final n in names)
                      DropdownMenuEntry(value: n, label: n),
                  ],
                ),
              const SizedBox(height: 12),
              SizedBox(
                height: 220,
                child: strengthSeries.isEmpty
                    ? const Center(child: Text('Need more completed sessions'))
                    : _LineStrengthChart(points: strengthSeries),
              ),
              const SizedBox(height: 24),
              Text('Plateau watch', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              ...names.take(8).map((n) {
                final flag = looksLikePlateau(n, completed);
                return ListTile(
                  title: Text(n),
                  trailing: flag
                      ? const Chip(label: Text('Review'))
                      : const Icon(Icons.check, color: Colors.greenAccent),
                  subtitle: flag
                      ? const Text('Top set unchanged last 3 sessions')
                      : const Text('Progressing or not enough data'),
                );
              }),
            ],
          );
        },
      ),
    );
  }

  Map<String, double> _computePrs(List<Workout> workouts) {
    final map = <String, double>{};
    for (final w in workouts) {
      for (final ex in w.exercises) {
        for (final s in ex.sets.where((x) => x.completed)) {
          final prev = map[ex.name] ?? 0;
          if (s.weight > prev) map[ex.name] = s.weight;
        }
      }
    }
    return map;
  }

  List<_WeekVol> _weeklyVolume(List<Workout> workouts) {
    final map = <String, double>{};
    for (final w in workouts) {
      final key = _weekKey(w.date);
      map[key] = (map[key] ?? 0) + w.computedTotalVolume;
    }
    final keys = map.keys.toList()..sort();
    return [
      for (final k in keys) _WeekVol(k, map[k]!),
    ];
  }

  String _weekKey(DateTime d) {
    final monday = d.subtract(Duration(days: d.weekday - 1));
    return DateFormat('y-MM-dd').format(monday);
  }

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
}

class _WeekVol {
  _WeekVol(this.label, this.volume);
  final String label;
  final double volume;
}

class _Point {
  _Point(this.x, this.y);
  final double x;
  final double y;
}

class _VolumeChart extends StatelessWidget {
  const _VolumeChart({required this.points});
  final List<_WeekVol> points;

  @override
  Widget build(BuildContext context) {
    final maxY = points.map((p) => p.volume).fold<double>(0, (a, b) => a > b ? a : b);
    return BarChart(
      BarChartData(
        gridData: const FlGridData(show: false),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (v, m) {
                final i = v.toInt();
                if (i < 0 || i >= points.length) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    points[i].label.substring(5),
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 36,
              getTitlesWidget: (v, m) => Text(
                v.toInt().toString(),
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        barGroups: [
          for (var i = 0; i < points.length; i++)
            BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: points[i].volume,
                  width: 14,
                  borderRadius: BorderRadius.circular(6),
                  color: Theme.of(context).colorScheme.primary,
                ),
              ],
            ),
        ],
        maxY: maxY < 1 ? 100 : maxY * 1.15,
      ),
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
        gridData: FlGridData(show: true, drawVerticalLine: false),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (_, _) => const SizedBox.shrink(),
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 36,
              getTitlesWidget: (v, m) => Text(
                v.toInt().toString(),
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        lineBarsData: [
          LineChartBarData(
            spots: [
              for (final p in points) FlSpot(p.x, p.y),
            ],
            isCurved: true,
            barWidth: 3,
            dotData: const FlDotData(show: true),
            color: Theme.of(context).colorScheme.tertiary,
          ),
        ],
        minX: minX,
        maxX: maxX,
        minY: 0,
        maxY: maxY * 1.1,
      ),
    );
  }
}
