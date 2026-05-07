import 'package:flutter/material.dart';

import '../services/recommendation_engine.dart';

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
    final Color bg;
    final Color border;
    switch (severity) {
      case RecommendationSeverity.rest:
        bg = scheme.errorContainer.withValues(alpha: 0.35);
        border = scheme.error;
        break;
      case RecommendationSeverity.caution:
        bg = scheme.tertiaryContainer.withValues(alpha: 0.45);
        border = scheme.tertiary;
        break;
      case RecommendationSeverity.ok:
        bg = scheme.primaryContainer.withValues(alpha: 0.35);
        border = scheme.primary;
        break;
    }
    return Card(
      color: bg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: border.withValues(alpha: 0.5)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              headline,
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              detail,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}
