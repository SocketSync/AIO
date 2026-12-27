import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/category_item.dart';
import '../models/category_spending_trend.dart';
import '../models/transaction_record.dart';
import '../providers/transaction_provider.dart';
import '../theme/app_theme.dart';

class CategorySpendingTrendCard extends StatelessWidget {
  final List<TransactionRecord>? transactions;
  final DateTime? referenceDate;
  final int months;

  const CategorySpendingTrendCard({
    super.key,
    this.transactions,
    this.referenceDate,
    this.months = 3,
  });

  List<TransactionRecord> _resolveTransactions(BuildContext context) {
    if (transactions != null) return transactions!;
    try {
      return Provider.of<TransactionProvider>(context).transactions;
    } on ProviderNotFoundException {
      return const <TransactionRecord>[];
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final txList = _resolveTransactions(context);
    final summary = CategorySpendingTrendCalculator.compute(
      txList,
      now: referenceDate,
      months: months,
    );
    final fmtMoney = NumberFormat('#,##0.00');
    final fmtMonth = DateFormat('MMM');

    final cardBg = isDark ? const Color(0xFF131C31) : AppColors.surfaceContainerLowest;
    final borderColor = isDark ? const Color(0xFF1E293B) : AppColors.borderNeutral;
    final titleColor = isDark ? const Color(0xFFF1F5F9) : AppColors.primary;
    final mutedColor = isDark ? const Color(0xFF94A3B8) : AppColors.textMuted;
    final subBg = isDark ? const Color(0xFF0F172A) : AppColors.surfaceContainerLow;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTheme.cardPadding),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: isDark ? 0.25 : 0.08),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  Icons.trending_up_rounded,
                  color: isDark ? AppColors.primaryFixedDim : AppColors.primary,
                  size: 19,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Category Spending Trends',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: titleColor,
                      ),
                    ),
                    Text(
                      '${summary.months.length}-month comparison • categories with 2+ months',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: mutedColor),
                    ),
                  ],
                ),
              ),
              if (summary.hasTrends)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: isDark ? 0.25 : 0.08),
                    borderRadius: BorderRadius.circular(AppTheme.pillBorderRadius),
                  ),
                  child: Text(
                    '${summary.items.length} tracked',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: isDark ? AppColors.primaryFixedDim : AppColors.primary,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (!summary.hasTrends)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: subBg,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.bar_chart_rounded, size: 22, color: mutedColor),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Not enough multi-month data yet',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: isDark ? const Color(0xFFF1F5F9) : AppColors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          'Log expenses in the same category across at least 2 months to unlock spending trend comparisons.',
                          style: TextStyle(fontSize: 12, height: 1.35, color: mutedColor),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          else ...[
            ...summary.items.take(5).map((item) {
              final category = CategoryItem.getById(item.categoryId);
              final Color badgeColor;
              final Color badgeBg;
              final String badgeText;
              final IconData trendIcon;

              switch (item.direction) {
                case TrendDirection.up:
                  badgeColor = AppColors.alertCoral;
                  badgeBg = AppColors.alertCoralSubtle;
                  badgeText = '+${item.percentChange.toStringAsFixed(1)}%';
                  trendIcon = Icons.arrow_upward_rounded;
                case TrendDirection.down:
                  badgeColor = AppColors.secondary;
                  badgeBg = AppColors.growthMintSubtle;
                  badgeText = '${item.percentChange.toStringAsFixed(1)}%';
                  trendIcon = Icons.arrow_downward_rounded;
                case TrendDirection.stable:
                  badgeColor = mutedColor;
                  badgeBg = isDark
                      ? const Color(0xFF1E293B)
                      : AppColors.surfaceContainerHigh;
                  badgeText = 'Stable';
                  trendIcon = Icons.horizontal_rule_rounded;
              }

              final maxAmt = item.maxMonthlyAmount;

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: subBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: category.color.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(category.icon, size: 16, color: category.color),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  category.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: isDark ? const Color(0xFFF1F5F9) : AppColors.onSurface,
                                  ),
                                ),
                                Text(
                                  'RM ${fmtMoney.format(item.previousAmount)} → RM ${fmtMoney.format(item.currentAmount)}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 11, color: mutedColor),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: badgeBg,
                              borderRadius: BorderRadius.circular(AppTheme.pillBorderRadius),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(trendIcon, size: 12, color: badgeColor),
                                const SizedBox(width: 3),
                                Text(
                                  badgeText,
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: badgeColor,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: item.monthlyPoints.map((point) {
                          final fraction =
                              maxAmt > 0 ? (point.amount / maxAmt).clamp(0.0, 1.0) : 0.0;
                          return Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 3),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(4),
                                    child: LinearProgressIndicator(
                                      value: fraction,
                                      minHeight: 6,
                                      backgroundColor: isDark
                                          ? const Color(0xFF1E293B)
                                          : AppColors.surfaceContainerHighest,
                                      valueColor: AlwaysStoppedAnimation<Color>(category.color),
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${fmtMonth.format(point.month)}: RM ${point.amount.toStringAsFixed(0)}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 9.5, color: mutedColor),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              );
            }),
            if (summary.insufficientDataCategoryCount > 0)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  '${summary.insufficientDataCategoryCount} other '
                  '${summary.insufficientDataCategoryCount == 1 ? 'category needs' : 'categories need'} '
                  'at least 2 months of data before showing trends.',
                  style: TextStyle(fontSize: 11, color: mutedColor),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
