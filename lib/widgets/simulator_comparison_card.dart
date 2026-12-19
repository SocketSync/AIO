import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Baseline vs. simulated scenario totals used by [SimulatorComparisonCard] (AIO-180).
class ScenarioMetrics {
  final double baselineSavings;
  final double projectedSavings;
  final double baselineRunwayMonths;
  final double projectedRunwayMonths;
  final int horizonMonths;
  final String currency;

  const ScenarioMetrics({
    required this.baselineSavings,
    required this.projectedSavings,
    this.baselineRunwayMonths = 0,
    this.projectedRunwayMonths = 0,
    this.horizonMonths = 12,
    this.currency = 'RM',
  });

  double get delta => projectedSavings - baselineSavings;

  double get percentageChange {
    if (baselineSavings == 0) {
      return projectedSavings == 0 ? 0 : (projectedSavings > 0 ? 100 : -100);
    }
    return (delta / baselineSavings.abs()) * 100;
  }
}

/// Side-by-side comparison card contrasting baseline vs. projected financial
/// simulator outcomes with delta badges and normalized progress bars (AIO-180).
class SimulatorComparisonCard extends StatelessWidget {
  final ScenarioMetrics metrics;

  const SimulatorComparisonCard({
    super.key,
    required this.metrics,
  });

  String _formatAmount(double value) {
    final absVal = value.abs().round();
    final prefix = value < 0 ? '-' : '';
    return '$prefix${metrics.currency} $absVal';
  }

  String _formatDelta(double delta) {
    if (delta == 0) return '${metrics.currency} 0';
    final sign = delta > 0 ? '+' : '-';
    return '$sign${metrics.currency} ${delta.abs().round()}';
  }

  @override
  Widget build(BuildContext context) {
    final delta = metrics.delta;
    final pct = metrics.percentageChange;
    final isPositive = delta > 0;
    final isNegative = delta < 0;

    final Color deltaBg = isPositive
        ? AppColors.growthMintSubtle
        : (isNegative ? AppColors.alertCoralSubtle : AppColors.surfaceContainerHigh);
    final Color deltaFg = isPositive
        ? AppColors.secondary
        : (isNegative ? AppColors.alertCoral : AppColors.textMuted);

    final maxVal = [
      metrics.baselineSavings.abs(),
      metrics.projectedSavings.abs(),
      1.0,
    ].reduce((a, b) => a > b ? a : b);

    final baselineRatio = (metrics.baselineSavings.abs() / maxVal).clamp(0.08, 1.0);
    final projectedRatio = (metrics.projectedSavings.abs() / maxVal).clamp(0.08, 1.0);

    return Container(
      padding: const EdgeInsets.all(AppTheme.cardPadding),
      decoration: AppTheme.cardDecoration(
        color: AppColors.surfaceContainerLowest,
        borderColor: AppColors.borderNeutral,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${metrics.horizonMonths}-Month Scenario Comparison',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: deltaBg,
                  borderRadius: BorderRadius.circular(AppTheme.pillBorderRadius),
                ),
                child: Text(
                  '${_formatDelta(delta)} (${pct >= 0 ? '+' : ''}${pct.toStringAsFixed(0)}%)',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: deltaFg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _MetricTile(
                  label: 'Baseline',
                  amountText: _formatAmount(metrics.baselineSavings),
                  runwayText: '${metrics.baselineRunwayMonths.toStringAsFixed(1)} mo runway',
                  accentColor: AppColors.onSurfaceVariant,
                  backgroundColor: AppColors.surfaceContainerLow,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricTile(
                  label: 'Projected',
                  amountText: _formatAmount(metrics.projectedSavings),
                  runwayText: '${metrics.projectedRunwayMonths.toStringAsFixed(1)} mo runway',
                  accentColor: isNegative ? AppColors.alertCoral : AppColors.primary,
                  backgroundColor: AppColors.primary.withValues(alpha: 0.05),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _BarRow(
            label: 'Baseline',
            fraction: baselineRatio,
            color: AppColors.outlineVariant,
          ),
          const SizedBox(height: 8),
          _BarRow(
            label: 'Projected',
            fraction: projectedRatio,
            color: isNegative ? AppColors.alertCoral : AppColors.secondary,
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String amountText;
  final String runwayText;
  final Color accentColor;
  final Color backgroundColor;

  const _MetricTile({
    required this.label,
    required this.amountText,
    required this.runwayText,
    required this.accentColor,
    required this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            amountText,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: accentColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            runwayText,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _BarRow extends StatelessWidget {
  final String label;
  final double fraction;
  final Color color;

  const _BarRow({
    required this.label,
    required this.fraction,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 64,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.onSurfaceVariant,
            ),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: fraction,
              minHeight: 8,
              backgroundColor: AppColors.surfaceContainerHigh,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ),
      ],
    );
  }
}
