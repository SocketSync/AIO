import 'package:flutter/material.dart';

import '../models/budget_threshold_alert.dart';
import '../theme/app_theme.dart';

class BudgetThresholdBanner extends StatelessWidget {
  final List<BudgetThresholdAlert> alerts;
  final VoidCallback? onDismiss;

  const BudgetThresholdBanner({
    super.key,
    required this.alerts,
    this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    if (alerts.isEmpty) {
      return const SizedBox.shrink();
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasExceeded = alerts.any((a) => a.isExceeded);
    final primaryAlert = alerts.first;

    final Color accentColor = hasExceeded
        ? AppColors.alertCoral
        : const Color(0xFFD97706); // amber warning
    final Color bgColor = hasExceeded
        ? (isDark ? const Color(0xFF3A1A1E) : AppColors.alertCoralSubtle)
        : (isDark ? const Color(0xFF3B2B10) : const Color(0xFFFEF3C7));
    final Color borderColor = accentColor.withValues(alpha: isDark ? 0.55 : 0.35);
    final Color titleColor = isDark ? const Color(0xFFF8FAFC) : AppColors.onSurface;
    final Color bodyColor = isDark ? const Color(0xFFE2E8F0) : AppColors.onSurfaceVariant;

    final String headline = hasExceeded
        ? (alerts.length == 1
            ? 'Budget Exceeded Alert'
            : '${alerts.where((a) => a.isExceeded).length} Budget Limit(s) Exceeded')
        : (alerts.length == 1
            ? 'Approaching Budget Threshold'
            : '${alerts.length} Budgets Approaching Limit');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(AppTheme.inputBorderRadius),
        border: Border.all(color: borderColor, width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                hasExceeded ? Icons.error_rounded : Icons.warning_amber_rounded,
                color: accentColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  headline,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: titleColor,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppTheme.pillBorderRadius),
                ),
                child: Text(
                  '${primaryAlert.usagePercent.toStringAsFixed(0)}%',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: accentColor,
                  ),
                ),
              ),
              if (onDismiss != null) ...[
                const SizedBox(width: 4),
                IconButton(
                  tooltip: 'Dismiss notification',
                  onPressed: onDismiss,
                  icon: Icon(Icons.close_rounded, size: 17, color: bodyColor),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                ),
              ],
            ],
          ),
          const SizedBox(height: 6),
          ...alerts.take(3).map(
                (alert) => Padding(
                  padding: const EdgeInsets.only(top: 3),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        alert.isExceeded ? Icons.circle : Icons.circle_outlined,
                        size: 7,
                        color: alert.isExceeded
                            ? AppColors.alertCoral
                            : const Color(0xFFD97706),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          alert.message,
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.35,
                            color: bodyColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
        ],
      ),
    );
  }
}
