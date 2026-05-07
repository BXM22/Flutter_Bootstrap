import 'dart:math' as math;

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/muscle_group.dart';
import '../providers/insights_provider.dart';
import '../services/fatigue_engine.dart';
import '../services/health_sync_service.dart';
import '../theme/app_theme.dart';
import '../widgets/recovery_card.dart';

class RecoveryScreen extends ConsumerWidget {
  const RecoveryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snap = ref.watch(fatigueSnapshotProvider);
    final rec = ref.watch(recommendationProvider);
    final weekly = ref.watch(weeklySummaryProvider);

    final scheme = Theme.of(context).colorScheme;
    final bottomPad = MediaQuery.paddingOf(context).bottom + 120;

    final recoveryScore = snap.recoveryScore.clamp(0, 100).toDouble();
    final status = _recoveryStatus(recoveryScore);
    final statusColor = switch (status) {
      _RecoveryStatus.optimal => scheme.primary,
      _RecoveryStatus.good => scheme.primary.withValues(alpha: 0.85),
      _RecoveryStatus.caution => scheme.secondary,
      _RecoveryStatus.low => scheme.error,
    };

    return Scaffold(
      backgroundColor: kPerfBackground,
      body: Column(
        children: [
          const _RecoveryHeader(),
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(20, 16, 20, bottomPad),
              children: [
                _GlassCard(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Align(
                        alignment: Alignment.topRight,
                        child: Text(
                          'Live Bio-Sync',
                          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                color: scheme.primary.withValues(alpha: 0.4),
                                letterSpacing: 2,
                              ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _RecoveryRing(
                        value: recoveryScore / 100,
                        ringColor: scheme.primary,
                        trackColor: Colors.white.withValues(alpha: 0.06),
                        number: recoveryScore.round().toString(),
                        label: status.label,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Your nervous system is ${(recoveryScore + 4).clamp(0, 100).round()}% recovered. '
                        '${status.recommendation}',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: kPerfOnSurfaceVariant,
                            ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth >= 640;
                    if (isWide) {
                      return Row(
                        children: [
                          Expanded(child: _muscleFatigueCard(context, snap)),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _bioMetricsCard(
                              context,
                              hrvMs: 64,
                              sleepHours: 7.2,
                            ),
                          ),
                        ],
                      );
                    }
                    return Column(
                      children: [
                        _muscleFatigueCard(context, snap),
                        const SizedBox(height: 16),
                        _bioMetricsCard(
                          context,
                          hrvMs: 64,
                          sleepHours: 7.2,
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),
                _GlassCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Weekly Trend',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelLarge
                                      ?.copyWith(
                                        color: Colors.white,
                                        letterSpacing: 1.2,
                                      ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Recovery stability is up 12%',
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(color: kPerfOnSurfaceVariant),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              _miniBar(scheme.primary.withValues(alpha: 0.2), 16),
                              const SizedBox(width: 4),
                              _miniBar(scheme.primary.withValues(alpha: 0.4), 24),
                              const SizedBox(width: 4),
                              _miniBar(scheme.primary.withValues(alpha: 0.2), 12),
                              const SizedBox(width: 4),
                              _miniBar(scheme.primary, 32),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 120,
                        child: _TrendSparkline(
                          color: scheme.primary,
                          values: const [0.32, 0.72, 0.54, 0.70, 0.63, 0.78, 0.90],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          _DayLabel('MON'),
                          _DayLabel('TUE'),
                          _DayLabel('WED'),
                          _DayLabel('THU'),
                          _DayLabel('FRI'),
                          _DayLabel('SAT'),
                          _DayLabel('SUN', highlight: true),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    'Action Items',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: Colors.white,
                          letterSpacing: 1.2,
                        ),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 132,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    children: const [
                      _ActionItemCard(
                        icon: Icons.hot_tub,
                        iconColor: kPerfPrimary,
                        title: 'Contrast Bath',
                        subtitle: '15 mins @ 12°C',
                      ),
                      SizedBox(width: 12),
                      _ActionItemCard(
                        icon: Icons.self_improvement,
                        iconColor: Color(0xFFFFE083),
                        title: 'Mobility Flow',
                        subtitle: 'Lower Body focus',
                      ),
                      SizedBox(width: 12),
                      _ActionItemCard(
                        icon: Icons.water_drop_outlined,
                        iconColor: kPerfPrimary,
                        title: 'Hydration +',
                        subtitle: '500ml Electrolytes',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                RecoveryInsightCard(
                  headline: rec.headline,
                  detail: rec.detail,
                  severity: rec.severity,
                ),
                const SizedBox(height: 16),
                _GlassCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Summary',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: Colors.white,
                              letterSpacing: 1.2,
                            ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        weekly,
                        style: Theme.of(context)
                            .textTheme
                            .bodyMedium
                            ?.copyWith(color: kPerfOnSurfaceVariant),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Icon(Icons.favorite_outline,
                              color: Colors.white.withValues(alpha: 0.6)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              HealthSyncService().isIos
                                  ? 'Bio-Metrics source: Apple HealthKit (placeholder)'
                                  : 'Bio-Metrics: available on iOS only',
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(color: kPerfOnSurfaceVariant),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: statusColor.withValues(alpha: 0.25),
                              ),
                            ),
                            child: Text(
                              status.label.toUpperCase(),
                              style: Theme.of(context)
                                  .textTheme
                                  .labelSmall
                                  ?.copyWith(
                                    color: statusColor,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 1.4,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _muscleFatigueCard(BuildContext context, FatigueSnapshot snap) {
    final scheme = Theme.of(context).colorScheme;

    double scoreFor(MuscleGroup g) =>
        (snap.muscleFatigue.scores[g] ?? 0).clamp(0, 100).toDouble();

    final legs = scoreFor(MuscleGroup.legs);
    final chest = scoreFor(MuscleGroup.chest);
    final back = scoreFor(MuscleGroup.back);

    return _GlassCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Muscle Fatigue',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: Colors.white,
                        letterSpacing: 1.2,
                      ),
                ),
              ),
              Icon(Icons.info_outline,
                  color: scheme.secondary, size: 20),
            ],
          ),
          const SizedBox(height: 14),
          _FatigueBar(
            label: 'Legs',
            value: legs / 100,
            valueText: '${legs.round()}% (High)',
            color: scheme.secondary,
          ),
          const SizedBox(height: 12),
          _FatigueBar(
            label: 'Chest',
            value: chest / 100,
            valueText: '${chest.round()}% (Low)',
            color: scheme.primary,
          ),
          const SizedBox(height: 12),
          _FatigueBar(
            label: 'Back',
            value: back / 100,
            valueText: '${back.round()}% (Med)',
            color: scheme.secondary.withValues(alpha: 0.75),
          ),
        ],
      ),
    );
  }

  Widget _bioMetricsCard(
    BuildContext context, {
    required int hrvMs,
    required double sleepHours,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return _GlassCard(
      padding: const EdgeInsets.all(16),
      tint: scheme.primary.withValues(alpha: 0.04),
      borderColor: scheme.primary.withValues(alpha: 0.20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bio-Metrics',
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                            color: scheme.primary,
                            letterSpacing: 1.2,
                          ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Source: Apple HealthKit',
                      style: Theme.of(context)
                          .textTheme
                          .labelSmall
                          ?.copyWith(color: kPerfOnSurfaceVariant),
                    ),
                  ],
                ),
              ),
              Icon(Icons.settings_input_antenna,
                  color: scheme.primary, size: 22),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _MetricTile(
                  label: 'HRV',
                  value: '$hrvMs',
                  unit: 'ms',
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _MetricTile(
                  label: 'Sleep',
                  value: sleepHours.toStringAsFixed(1),
                  unit: 'h',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _RecoveryHeader extends StatelessWidget {
  const _RecoveryHeader();

  static const _kAvatarUrl =
      'https://lh3.googleusercontent.com/aida-public/AB6AXuAPOoW1LLfDjOIJv7dZ3n9M9NTaQ9NF0ZEmAqFeRQ9GQ6iwHTk8uNp4f1QeXrJZfeyNZ-5tsJyP8pBA4mP1tz8_29yNG-OpBrTc7ZHmy9Gk81atqzrK0yIsP2sUbDfZ49mZL1hOJNB2fFsox-4TZlV8ZTuJ2rgamoJ04gM61PM8aA8j3UWk2JUBJftpu15T1CZUEi_JyK287ukGjYA-dtd58RsuXRfDS_MONbwTgWDU3kbcxsj7cPBeDClW-rT5Vb0C9zFdEZBfDDM';

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.paddingOf(context).top;
    return Container(
      height: top + 64,
      padding: EdgeInsets.fromLTRB(20, top + 12, 20, 12),
      decoration: BoxDecoration(
        color: const Color(0xCC121212),
        border: Border(
          bottom: BorderSide(color: Colors.white.withValues(alpha: 0.10)),
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 32,
            width: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: kPerfPrimary.withValues(alpha: 0.30)),
            ),
            clipBehavior: Clip.antiAlias,
            child: Image.network(
              _kAvatarUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                color: Colors.white.withValues(alpha: 0.06),
                child: const Icon(Icons.person, size: 18),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'PERFORMANCE',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: const Color(0xFFA3E635),
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                  fontStyle: FontStyle.italic,
                ),
          ),
          const Spacer(),
          IconButton(
            onPressed: () {},
            icon: Icon(Icons.notifications_none,
                color: Colors.white.withValues(alpha: 0.6)),
          ),
        ],
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  const _GlassCard({
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.tint,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsets padding;
  final Color? tint;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: (tint ?? Colors.white.withValues(alpha: 0.05)),
            border: Border.all(
              color: (borderColor ?? Colors.white.withValues(alpha: 0.10)),
            ),
          ),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

class _RecoveryRing extends StatelessWidget {
  const _RecoveryRing({
    required this.value,
    required this.ringColor,
    required this.trackColor,
    required this.number,
    required this.label,
  });

  final double value;
  final Color ringColor;
  final Color trackColor;
  final String number;
  final String label;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    return SizedBox(
      height: 192,
      width: 192,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            height: 192,
            width: 192,
            child: CircularProgressIndicator(
              value: 1,
              strokeWidth: 12,
              color: trackColor,
            ),
          ),
          SizedBox(
            height: 192,
            width: 192,
            child: Transform.rotate(
              angle: -math.pi / 2,
              child: CircularProgressIndicator(
                value: clamped,
                strokeWidth: 12,
                strokeCap: StrokeCap.round,
                backgroundColor: Colors.transparent,
                color: ringColor,
              ),
            ),
          ),
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                number,
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      fontSize: 48,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.4,
                      color: ringColor,
                      height: 1.0,
                    ),
              ),
              const SizedBox(height: 4),
              Text(
                label.toUpperCase(),
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: kPerfOnSurfaceVariant,
                      letterSpacing: 1.4,
                    ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FatigueBar extends StatelessWidget {
  const _FatigueBar({
    required this.label,
    required this.value,
    required this.valueText,
    required this.color,
  });

  final String label;
  final double value;
  final String valueText;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final v = value.clamp(0.0, 1.0);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: kPerfOnSurfaceVariant,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
              ),
            ),
            Text(
              valueText,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.1,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: SizedBox(
            height: 8,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(color: Colors.white.withValues(alpha: 0.06)),
                FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: v,
                  child: ColoredBox(color: color),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    required this.unit,
  });

  final String label;
  final String value;
  final String unit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.20),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: kPerfOnSurfaceVariant,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                  fontSize: 10,
                ),
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(width: 4),
              Padding(
                padding: const EdgeInsets.only(bottom: 2),
                child: Text(
                  unit,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: kPerfOnSurfaceVariant,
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

class _ActionItemCard extends StatelessWidget {
  const _ActionItemCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      child: _GlassCard(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: iconColor),
            const SizedBox(height: 12),
            Text(
              title,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: Colors.white,
                    letterSpacing: 0.2,
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: kPerfOnSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DayLabel extends StatelessWidget {
  const _DayLabel(this.text, {this.highlight = false});

  final String text;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.1,
            color: highlight ? kPerfPrimary : kPerfOnSurfaceVariant,
          ),
    );
  }
}

class _TrendSparkline extends StatelessWidget {
  const _TrendSparkline({
    required this.color,
    required this.values,
  });

  final Color color;
  final List<double> values;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _TrendSparklinePainter(
        color: color,
        values: values,
      ),
      child: const SizedBox.expand(),
    );
  }
}

class _TrendSparklinePainter extends CustomPainter {
  _TrendSparklinePainter({required this.color, required this.values});

  final Color color;
  final List<double> values;

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;

    final pts = <Offset>[];
    for (var i = 0; i < values.length; i++) {
      final x = (i / (values.length - 1)) * size.width;
      final y = (1 - values[i].clamp(0.0, 1.0)) * (size.height - 12) + 6;
      pts.add(Offset(x, y));
    }

    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (var i = 1; i < pts.length; i++) {
      final prev = pts[i - 1];
      final cur = pts[i];
      final cx = (prev.dx + cur.dx) / 2;
      path.quadraticBezierTo(cx, prev.dy, cur.dx, cur.dy);
    }

    final fill = Path.from(path)
      ..lineTo(pts.last.dx, size.height)
      ..lineTo(pts.first.dx, size.height)
      ..close();

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withValues(alpha: 0.45),
          color.withValues(alpha: 0.00),
        ],
      ).createShader(Offset.zero & size);
    canvas.drawPath(fill, fillPaint);

    final linePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, linePaint);
  }

  @override
  bool shouldRepaint(covariant _TrendSparklinePainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.values != values;
  }
}

Widget _miniBar(Color color, double h) {
  return Container(
    width: 4,
    height: h,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(999),
    ),
  );
}

enum _RecoveryStatus { optimal, good, caution, low }

extension on _RecoveryStatus {
  String get label => switch (this) {
        _RecoveryStatus.optimal => 'Optimal',
        _RecoveryStatus.good => 'Good',
        _RecoveryStatus.caution => 'Caution',
        _RecoveryStatus.low => 'Low',
      };

  String get recommendation => switch (this) {
        _RecoveryStatus.optimal => 'High-intensity training is recommended.',
        _RecoveryStatus.good => 'Training is recommended. Keep reps clean.',
        _RecoveryStatus.caution => 'Consider technique work or Zone 2.',
        _RecoveryStatus.low => 'Prioritize recovery and low-intensity movement.',
      };
}

_RecoveryStatus _recoveryStatus(double score) {
  if (score >= 75) return _RecoveryStatus.optimal;
  if (score >= 60) return _RecoveryStatus.good;
  if (score >= 40) return _RecoveryStatus.caution;
  return _RecoveryStatus.low;
}
