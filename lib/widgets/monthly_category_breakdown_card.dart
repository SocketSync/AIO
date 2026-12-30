import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/category_item.dart';
import '../models/monthly_category_breakdown.dart';
import '../models/transaction_record.dart';
import '../theme/app_theme.dart';

class MonthlyCategoryBreakdownCard extends StatefulWidget {
  final List<TransactionRecord> transactions;
  final bool isLoading;
  final String? errorMessage;
  final Future<void> Function()? onRetry;

  const MonthlyCategoryBreakdownCard({
    super.key,
    required this.transactions,
    required this.isLoading,
    this.errorMessage,
    this.onRetry,
  });

  @override
  State<MonthlyCategoryBreakdownCard> createState() =>
      _MonthlyCategoryBreakdownCardState();
}

class _MonthlyCategoryBreakdownCardState
    extends State<MonthlyCategoryBreakdownCard> {
  final NumberFormat _currencyFormat =
      NumberFormat.currency(symbol: 'RM ', decimalDigits: 2);
  late DateTime _selectedMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month);
  }

  void _changeMonth(int offset) {
    setState(() {
      _selectedMonth =
          DateTime(_selectedMonth.year, _selectedMonth.month + offset);
    });
  }

  @override
  Widget build(BuildContext context) {
    final breakdown = MonthlyCategoryBreakdown.fromTransactions(
      widget.transactions,
      _selectedMonth,
    );
    final totalExpenses =
        breakdown.fold<double>(0, (sum, item) => sum + item.amount);
    final currentMonth = DateTime.now();
    final canAdvance = _selectedMonth.year < currentMonth.year ||
        (_selectedMonth.year == currentMonth.year &&
            _selectedMonth.month < currentMonth.month);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkCard : AppColors.surfaceContainerLowest;
    final cardBorder = isDark ? AppColors.darkBorder : AppColors.borderNeutral;
    final titleColor = isDark ? AppColors.darkTextPrimary : AppColors.onSurface;
    final mutedColor = isDark ? AppColors.darkTextMuted : AppColors.textMuted;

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
              Expanded(
                child: Text(
                  'Monthly Category Breakdown',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: titleColor,
                  ),
                ),
              ),
              IconButton(
                key: const Key('category_month_previous'),
                tooltip: 'Previous month',
                visualDensity: VisualDensity.compact,
                onPressed: () => _changeMonth(-1),
                icon: Icon(Icons.chevron_left, color: titleColor),
              ),
              Text(
                DateFormat('MMMM yyyy').format(_selectedMonth),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: mutedColor,
                ),
              ),
              IconButton(
                key: const Key('category_month_next'),
                tooltip: 'Next month',
                visualDensity: VisualDensity.compact,
                onPressed: canAdvance ? () => _changeMonth(1) : null,
                icon: Icon(Icons.chevron_right, color: canAdvance ? titleColor : mutedColor),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (widget.isLoading)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 28),
              child: Center(
                child: CircularProgressIndicator(
                  color: isDark ? AppColors.primaryFixedDim : AppColors.primary,
                ),
              ),
            )
          else if (widget.errorMessage != null)
            _buildErrorState()
          else if (breakdown.isEmpty)
            _buildEmptyState()
          else ...[
            Text(
              'Total expenses  ${_currencyFormat.format(totalExpenses)}',
              style: TextStyle(
                fontSize: 13,
                color: mutedColor,
              ),
            ),
            const SizedBox(height: 12),
            ...breakdown.map(_buildCategoryRow),
          ],
        ],
      ),
    );
  }

  Widget _buildCategoryRow(MonthlyCategoryTotal item) {
    final category = CategoryItem.getById(item.categoryId);
    final percentage = (item.percentage * 100).round();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: category.color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(category.icon, color: category.color, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  category.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _currencyFormat.format(item.amount),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 38,
                child: Text(
                  '$percentage%',
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.only(left: 46),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: item.percentage.clamp(0.0, 1.0),
                minHeight: 6,
                backgroundColor: AppColors.borderNeutral,
                valueColor: AlwaysStoppedAnimation<Color>(category.color),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.pie_chart_outline,
              size: 34,
              color: AppColors.textMuted.withValues(alpha: 0.7),
            ),
            const SizedBox(height: 8),
            const Text(
              'No expenses recorded for this month.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Center(
        child: Column(
          children: [
            const Icon(Icons.cloud_off_outlined, color: AppColors.error),
            const SizedBox(height: 8),
            const Text(
              'Could not load category spending. Please try again.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.textMuted),
            ),
            if (widget.onRetry != null)
              TextButton(
                onPressed: widget.onRetry,
                child: const Text('Retry'),
              ),
          ],
        ),
      ),
    );
  }
}
