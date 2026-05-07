import 'package:flutter/material.dart';

import '../services/recommendation_engine.dart';
import 'glass_card.dart';

class RecoveryInsightCard extends StatelessWidget {
  const RecoveryInsightCard({
    super.key,
    required this.headline,
    required this.detail,
    required this.severity,
  });

  final String headline;
  final String detail;
  final RecommendationSeverity severity;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final Color tint;
    final Color border;
    switch (severity) {
      case RecommendationSeverity.rest:
        tint = scheme.error.withValues(alpha: 0.08);
        border = scheme.error;
        break;
      case RecommendationSeverity.caution:
        tint = scheme.tertiary.withValues(alpha: 0.08);
        border = scheme.tertiary;
        break;
      case RecommendationSeverity.ok:
        tint = scheme.primary.withValues(alpha: 0.08);
        border = scheme.primary;
        break;
    }
    return GlassCard(
      borderRadius: 16,
      padding: const EdgeInsets.all(16),
      tint: tint,
      borderColor: border.withValues(alpha: 0.35),
      gradient: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            headline,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text(
            detail,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }
}
