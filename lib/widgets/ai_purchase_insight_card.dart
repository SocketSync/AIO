import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../providers/transaction_provider.dart';
import '../theme/app_theme.dart';
import 'formatted_ai_text.dart';

class AiPurchaseInsightCard extends StatefulWidget {
  const AiPurchaseInsightCard({super.key});

  @override
  State<AiPurchaseInsightCard> createState() => _AiPurchaseInsightCardState();
}

class _AiPurchaseInsightCardState extends State<AiPurchaseInsightCard> {
  bool _showHistory = false;

  @override
  Widget build(BuildContext context) {
    return Consumer<TransactionProvider>(
      builder: (context, provider, _) {
        final hasEnoughExpenses = provider.recentExpenseCount >= 3;
        final insight = provider.recentAiPurchaseInsight;
        final error = provider.recentAiPurchaseInsightError;
        final generatedAt = provider.recentAiPurchaseInsightGeneratedAt;
        final history = provider.aiInsightHistory;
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
              if (hasEnoughExpenses || history.isNotEmpty) ...[
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  alignment: WrapAlignment.end,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (history.isNotEmpty)
                      TextButton.icon(
                        onPressed: () =>
                            setState(() => _showHistory = !_showHistory),
                        icon: Icon(
                          _showHistory
                              ? Icons.expand_less_rounded
                              : Icons.history_rounded,
                          size: 17,
                        ),
                        label: Text('History (${history.length})'),
                      ),
                    if (hasEnoughExpenses)
                      TextButton.icon(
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
                  ],
                ),
              ],
              if (_showHistory && history.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.borderNeutral),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Previous Insights History',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: AppColors.onSurface,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () async {
                              await provider.clearAiInsightHistory();
                              if (mounted) {
                                setState(() => _showHistory = false);
                              }
                            },
                            style: TextButton.styleFrom(
                              visualDensity: VisualDensity.compact,
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                            ),
                            child: const Text(
                              'Clear History',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.alertCoral,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Text(
                        'Stored locally on this device • Up to 20 recent insights',
                        style: TextStyle(
                          fontSize: 10.5,
                          color: AppColors.textMuted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...history.map(
                        (entry) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainerLowest,
                              borderRadius: BorderRadius.circular(10),
                              border:
                                  Border.all(color: AppColors.borderNeutral),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        DateFormat('MMM d, h:mm a')
                                            .format(entry.generatedAt),
                                        style: const TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w600,
                                          color: AppColors.textMuted,
                                        ),
                                      ),
                                    ),
                                    _EngineBadge(isFallback: entry.isFallback),
                                    IconButton(
                                      tooltip: 'Delete insight',
                                      onPressed: () => provider
                                          .deleteAiInsightHistoryEntry(entry.id),
                                      icon: const Icon(Icons.close_rounded,
                                          size: 14, color: AppColors.textMuted),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(
                                          minWidth: 24, minHeight: 24),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  entry.insight,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    height: 1.35,
                                    color: AppColors.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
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
