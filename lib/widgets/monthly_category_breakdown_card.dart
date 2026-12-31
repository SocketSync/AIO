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

    final semantic = context.semanticColors;

    return RepaintBoundary(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: semantic.surfaceCard,
          borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
          border: Border.all(color: semantic.borderSubtle),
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
                      color: semantic.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  key: const Key('category_month_previous'),
                  tooltip: 'Previous month',
                  visualDensity: VisualDensity.compact,
                  onPressed: () => _changeMonth(-1),
                  icon: Icon(Icons.chevron_left, color: semantic.textPrimary),
                ),
                Text(
                  DateFormat('MMMM yyyy').format(_selectedMonth),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: semantic.textSecondary,
                  ),
                ),
                IconButton(
                  key: const Key('category_month_next'),
                  tooltip: 'Next month',
                  visualDensity: VisualDensity.compact,
                  onPressed: canAdvance ? () => _changeMonth(1) : null,
                  icon: Icon(
                    Icons.chevron_right,
                    color: canAdvance ? semantic.textPrimary : semantic.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (widget.isLoading)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 28),
                child: Center(
                  child: CircularProgressIndicator(
                    color: semantic.accentPrimary,
                  ),
                ),
              )
            else if (widget.errorMessage != null)
              _buildErrorState(semantic)
            else if (breakdown.isEmpty)
              _buildEmptyState(semantic)
            else ...[
              Text(
                'Total expenses  ${_currencyFormat.format(totalExpenses)}',
                style: TextStyle(
                  fontSize: 13,
                  color: semantic.textSecondary,
                ),
              ),
              const SizedBox(height: 12),
              ...breakdown.map((item) => _buildCategoryRow(item, semantic)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryRow(
    MonthlyCategoryTotal item,
    AppSemanticColors semantic,
  ) {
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
                  color: category.color.withValues(alpha: 0.16),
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
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: semantic.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _currencyFormat.format(item.amount),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: semantic.textPrimary,
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 38,
                child: Text(
                  '$percentage%',
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 12,
                    color: semantic.textSecondary,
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
                backgroundColor: semantic.trackBackground,
                valueColor: AlwaysStoppedAnimation<Color>(category.color),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(AppSemanticColors semantic) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.pie_chart_outline,
              size: 34,
              color: semantic.textSecondary.withValues(alpha: 0.75),
            ),
            const SizedBox(height: 8),
            Text(
              'No expenses recorded for this month.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: semantic.textSecondary),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState(AppSemanticColors semantic) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 20),
      child: Center(
        child: Column(
          children: [
            Icon(Icons.cloud_off_outlined, color: semantic.textExpense),
            const SizedBox(height: 8),
            Text(
              'Could not load category spending. Please try again.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: semantic.textSecondary),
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
