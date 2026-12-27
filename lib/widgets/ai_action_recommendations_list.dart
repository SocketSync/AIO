import 'package:flutter/material.dart';

import '../services/ai_action_recommendation_engine.dart';
import '../theme/app_theme.dart';

/// Interactive Material 3 list presenting prioritized AI action recommendations.
class AiActionRecommendationsList extends StatelessWidget {
  final List<AiActionRecommendation> recommendations;
  final String currencySymbol;
  final ValueChanged<AiActionRecommendation>? onApply;
  final ValueChanged<AiActionRecommendation>? onDismiss;

  const AiActionRecommendationsList({
    super.key,
    required this.recommendations,
    this.currencySymbol = 'RM',
    this.onApply,
    this.onDismiss,
  });

  Color _priorityBg(RecommendationPriority p) {
    switch (p) {
      case RecommendationPriority.high:
        return AppColors.alertCoralSubtle;
      case RecommendationPriority.medium:
        return AppColors.primary.withValues(alpha: 0.12);
      case RecommendationPriority.low:
        return AppColors.growthMintSubtle;
    }
  }

  Color _priorityFg(RecommendationPriority p) {
    switch (p) {
      case RecommendationPriority.high:
        return AppColors.alertCoral;
      case RecommendationPriority.medium:
        return AppColors.primary;
      case RecommendationPriority.low:
        return AppColors.secondary;
    }
  }

  String _priorityLabel(RecommendationPriority p) {
    switch (p) {
      case RecommendationPriority.high:
        return 'High';
      case RecommendationPriority.medium:
        return 'Medium';
      case RecommendationPriority.low:
        return 'Low';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (recommendations.isEmpty) {
      return const Card(
        color: AppColors.surfaceContainerLowest,
        child: Padding(
          padding: EdgeInsets.all(AppTheme.cardPadding),
          child: Text(
            'No action recommendations right now — your spending looks balanced.',
            style: TextStyle(color: AppColors.textMuted),
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final rec in recommendations)
          Card(
            key: ValueKey('rec_${rec.id}'),
            color: AppColors.surfaceContainerLowest,
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
              side: const BorderSide(color: AppColors.borderNeutral),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.cardPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: _priorityBg(rec.priority),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          _priorityLabel(rec.priority),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: _priorityFg(rec.priority),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Impact: $currencySymbol ${rec.estimatedMonthlySavings.toStringAsFixed(0)}/mo',
                          textAlign: TextAlign.right,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.secondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    rec.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    rec.rationale,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textMuted,
                    ),
                  ),
                  if (onApply != null || onDismiss != null) ...[
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (onDismiss != null)
                          TextButton(
                            onPressed: () => onDismiss!(rec),
                            child: const Text('Dismiss'),
                          ),
                        if (onApply != null)
                          FilledButton(
                            onPressed: () => onApply!(rec),
                            child: const Text('Apply'),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),
      ],
    );
  }
}
