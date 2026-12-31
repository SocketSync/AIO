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
        final semantic = context.semanticColors;
        final cardBg = semantic.surfaceCard;
        final cardBorder = semantic.borderSubtle;
        final titleColor = semantic.textPrimary;
        final bodyColor = semantic.textSecondary;
        final mutedColor = semantic.textSecondary;

        return RepaintBoundary(
          child: Container(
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
                      color: semantic.chipBg,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.auto_awesome,
                      color: semantic.accentPrimary,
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
                        color: semantic.accentPrimary,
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
                    color: semantic.surfaceElevated,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: semantic.borderSubtle),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Previous Insights History',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: semantic.textPrimary,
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
                            child: Text(
                              'Clear History',
                              style: TextStyle(
                                fontSize: 11,
                                color: semantic.textExpense,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Text(
                        'Stored locally on this device • Up to 20 recent insights',
                        style: TextStyle(
                          fontSize: 10.5,
                          color: semantic.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...history.map(
                        (entry) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: semantic.surfaceCard,
                              borderRadius: BorderRadius.circular(10),
                              border:
                                  Border.all(color: semantic.borderSubtle),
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
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w600,
                                          color: semantic.textSecondary,
                                        ),
                                      ),
                                    ),
                                    _EngineBadge(isFallback: entry.isFallback),
                                    IconButton(
                                      tooltip: 'Delete insight',
                                      onPressed: () => provider
                                          .deleteAiInsightHistoryEntry(entry.id),
                                      icon: Icon(Icons.close_rounded,
                                          size: 14, color: semantic.textSecondary),
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(
                                          minWidth: 24, minHeight: 24),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  entry.insight,
                                  style: TextStyle(
                                    fontSize: 12,
                                    height: 1.35,
                                    color: semantic.textPrimary,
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
    final semantic = context.semanticColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isFallback ? semantic.badgeBg : semantic.chipBg,
        borderRadius: BorderRadius.circular(AppTheme.pillBorderRadius),
      ),
      child: Text(
        isFallback ? 'Pattern fallback' : 'AI insight',
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: isFallback ? semantic.badgeText : semantic.chipText,
        ),
      ),
    );
  }
}
