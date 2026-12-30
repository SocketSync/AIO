import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/transaction_provider.dart';
import '../theme/app_theme.dart';
import 'formatted_ai_text.dart';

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
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final cardBg = isDark ? const Color(0xFF131C31) : AppColors.surfaceContainerLowest;
        final cardBorder = isDark ? const Color(0xFF1E293B) : AppColors.borderNeutral;
        final titleColor = isDark ? const Color(0xFFF1F5F9) : AppColors.onSurface;
        final bodyColor = isDark ? const Color(0xFFCBD5E1) : AppColors.onSurfaceVariant;
        final mutedColor = isDark ? const Color(0xFF94A3B8) : AppColors.textMuted;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
            border: Border.all(color: cardBorder),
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
                      color: (isDark ? AppColors.primaryFixedDim : AppColors.primary).withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.auto_awesome,
                      color: isDark ? AppColors.primaryFixedDim : AppColors.primary,
                      size: 19,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '14-Day Purchase Insights',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: titleColor,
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
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: bodyColor,
                  ),
                )
              else if (provider.isGeneratingRecentAiPurchaseInsight)
                Row(
                  children: [
                    SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: isDark ? AppColors.primaryFixedDim : AppColors.primary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Reviewing your recent purchase patterns...',
                        style: TextStyle(
                          fontSize: 13,
                          color: bodyColor,
                        ),
                      ),
                    ),
                  ],
                )
              else if (insight != null) ...[
                FormattedAiText(
                  text: insight,
                  baseStyle: TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    color: titleColor,
                  ),
                ),
                if (generatedAt != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Generated ${DateFormat('MMM d, h:mm a').format(generatedAt)}',
                    style: TextStyle(
                      fontSize: 11,
                      color: mutedColor,
                    ),
                  ),
                ],
                if (error != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    TextSanitizer.toPlainText(error),
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.error,
                    ),
                  ),
                ],
              ] else if (error != null) ...[
                Text(
                  TextSanitizer.toPlainText(error),
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.error,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Local pattern-based fallback',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: mutedColor,
                  ),
                ),
                const SizedBox(height: 4),
                FormattedAiText(
                  text: provider.aiPurchaseInsight,
                  baseStyle: TextStyle(
                    fontSize: 13,
                    height: 1.4,
                    color: bodyColor,
                  ),
                ),
              ] else
                Text(
                  'Generate a practical insight based on your recent expense patterns.',
                  style: TextStyle(
                    fontSize: 13,
                    color: bodyColor,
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
