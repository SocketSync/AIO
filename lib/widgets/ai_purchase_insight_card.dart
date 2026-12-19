import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/transaction_provider.dart';
import '../theme/app_theme.dart';
import '../utils/date_time_formatter.dart';
import 'insight_disclaimer_banner.dart';

class AiPurchaseInsightCard extends StatelessWidget {
  const AiPurchaseInsightCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TransactionProvider>(
      builder: (context, provider, _) {
        final hasEnoughExpenses = provider.recentExpenseCount >= 3;
        final insight = provider.recentAiPurchaseInsight;
        final error = provider.recentAiPurchaseInsightError;
        final generatedAt = provider.recentAiPurchaseInsightGeneratedAt;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
            border: Border.all(color: AppColors.borderNeutral),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.auto_awesome,
                      color: AppColors.primary,
                      size: 19,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      '14-Day Purchase Insights',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.onSurface,
                      ),
                    ),
                  ),
                  if (insight != null)
                    _EngineBadge(
                        isFallback: provider.recentAiPurchaseInsightEngine ==
                            'smart-pattern-agent'),
                ],
              ),
              const SizedBox(height: 12),
              if (!hasEnoughExpenses)
                Text(
                  'Log at least 3 expenses from the last 14 days to generate a personalized purchase insight. '
                  'You have ${provider.recentExpenseCount}.',
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: AppColors.onSurfaceVariant,
                  ),
                )
              else if (provider.isGeneratingRecentAiPurchaseInsight)
                const Row(
                  children: [
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.primary,
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Reviewing your recent purchase patterns...',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                )
              else if (insight != null) ...[
                Text(
                  insight,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    color: AppColors.onSurface,
                  ),
                ),
                if (generatedAt != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Generated ${AppDateTimeFormatter.formatDateTime(generatedAt)}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
                if (error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    error,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.error,
                    ),
                  ),
                ],
              ] else if (error != null) ...[
                Text(
                  error,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.error,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Local pattern-based fallback',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  provider.aiPurchaseInsight,
                  style: const TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ] else
                const Text(
                  'Generate a practical insight based on your recent expense patterns.',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              if (hasEnoughExpenses) ...[
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: provider.isGeneratingRecentAiPurchaseInsight
                        ? null
                        : () => provider.generateRecentAiPurchaseInsight(
                              forceRefresh: insight != null,
                            ),
                    icon: Icon(
                      insight == null ? Icons.auto_awesome : Icons.refresh,
                      size: 17,
                    ),
                    label: Text(insight == null
                        ? 'Generate insight'
                        : 'Refresh insight'),
                  ),
                ),
              ],
              const SizedBox(height: 8),
              const InsightDisclaimerBanner(compact: true),
            ],
          ),
        );
      },
    );
  }
}

class _EngineBadge extends StatelessWidget {
  final bool isFallback;

  const _EngineBadge({required this.isFallback});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: (isFallback ? AppColors.textMuted : AppColors.primary)
            .withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppTheme.pillBorderRadius),
      ),
      child: Text(
        isFallback ? 'Pattern fallback' : 'AI insight',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: isFallback ? AppColors.textMuted : AppColors.primary,
        ),
      ),
    );
  }
}
