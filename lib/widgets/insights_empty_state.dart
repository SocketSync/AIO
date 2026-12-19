import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Reusable empty-state widget shown when a user does not yet have enough
/// expense transactions to generate personalized AI spending insights (AIO-173).
class InsightsEmptyState extends StatelessWidget {
  final int currentCount;
  final int minimumRequired;
  final VoidCallback? onAddTransaction;
  final VoidCallback? onScanReceipt;

  const InsightsEmptyState({
    super.key,
    this.currentCount = 0,
    this.minimumRequired = 3,
    this.onAddTransaction,
    this.onScanReceipt,
  });

  @override
  Widget build(BuildContext context) {
    final safeMin = minimumRequired < 1 ? 1 : minimumRequired;
    final clampedCount = currentCount.clamp(0, safeMin);
    final remaining = (safeMin - clampedCount).clamp(0, safeMin);
    final progress = clampedCount / safeMin;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.cardDecoration(
        color: AppColors.surfaceContainerLowest,
        borderColor: AppColors.borderNeutral,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.insights_outlined,
              size: 28,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Unlock Your AI Spending Insights',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            remaining == 0
                ? 'You have enough recent expenses ready for AI analysis.'
                : 'Add $remaining more recent ${remaining == 1 ? 'expense' : 'expenses'} so FinWise can identify spending patterns and saving tips.',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              height: 1.45,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.pillBorderRadius),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 7,
              backgroundColor: AppColors.surfaceContainerHigh,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.secondary),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '$clampedCount of $safeMin transactions recorded',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            alignment: WrapAlignment.center,
            children: [
              ElevatedButton.icon(
                onPressed: onAddTransaction,
                icon: const Icon(Icons.add_circle_outline, size: 18),
                label: const Text('Add Transaction'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              if (onScanReceipt != null)
                OutlinedButton.icon(
                  onPressed: onScanReceipt,
                  icon: const Icon(Icons.document_scanner_outlined, size: 18),
                  label: const Text('Scan Receipt'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: const BorderSide(color: AppColors.borderNeutral),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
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
