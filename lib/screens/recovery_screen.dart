import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/muscle_group.dart';
import '../providers/insights_provider.dart';
import '../services/health_sync_service.dart';
import '../widgets/recovery_card.dart';

class RecoveryScreen extends ConsumerWidget {
  const RecoveryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snap = ref.watch(fatigueSnapshotProvider);
    final rec = ref.watch(recommendationProvider);
    final weekly = ref.watch(weeklySummaryProvider);

    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Recovery & insights')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Recovery score',
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 12),
          Center(
            child: SizedBox(
              height: 160,
              width: 160,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    height: 160,
                    width: 160,
                    child: CircularProgressIndicator(
                      value: snap.recoveryScore / 100,
                      strokeWidth: 12,
                      backgroundColor:
                          scheme.surfaceContainerHighest.withValues(alpha: 0.5),
                      color: scheme.primary,
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        snap.recoveryScore.round().toString(),
                        style: Theme.of(context).textTheme.displaySmall,
                      ),
                      Text(
                        '/ 100',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              'Weekly vol ${snap.weeklyVolume.round()} kg · '
              '${snap.daysTrainedInWindow} days in window',
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 24),
          RecoveryInsightCard(
            headline: rec.headline,
            detail: rec.detail,
            severity: rec.severity,
          ),
          const SizedBox(height: 24),
          Text('Muscle fatigue', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          for (final g in MuscleGroup.values)
            _MuscleBar(
              label: g.label,
              value: snap.muscleFatigue.scores[g] ?? 0,
            ),
          const SizedBox(height: 24),
          Text('Weekly summary', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(weekly, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 24),
          Text('Integrations', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          ListTile(
            leading: const Icon(Icons.favorite_outline),
            title: const Text('Apple Health'),
            subtitle: Text(
              HealthSyncService().isIos
                  ? 'HealthKit sync can be enabled in a future build.'
                  : 'Available on iOS only.',
            ),
          ),
        ],
      ),
    );
  }
}

class _MuscleBar extends StatelessWidget {
  const _MuscleBar({required this.label, required this.value});
  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(label)),
              Text('${value.round()}'),
            ],
          ),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: (value / 100).clamp(0, 1),
              minHeight: 10,
            ),
          ),
        ],
      ),
    );
  }
}
