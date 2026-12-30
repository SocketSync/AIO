import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/category_item.dart';
import '../models/transaction_record.dart';
import '../providers/finwise_extensions_provider.dart';
import '../providers/transaction_provider.dart';
import '../services/supabase_service.dart';
import '../theme/app_theme.dart';

/// Executive AI monthly financial summary card wired to `/api/ai-monthly-summary`
/// with a deterministic offline summary fallback.
class AiMonthlySummaryCard extends StatefulWidget {
  final double monthlyBudget;

  const AiMonthlySummaryCard({super.key, this.monthlyBudget = 2500.0});

  @override
  State<AiMonthlySummaryCard> createState() => _AiMonthlySummaryCardState();
}

class _AiMonthlySummaryCardState extends State<AiMonthlySummaryCard> {
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  bool _isLoading = false;
  String? _narrative;
  String? _engineBadge;

  T? _maybeWatch<T>() {
    try {
      return Provider.of<T>(context);
    } catch (_) {
      return null;
    }
  }

  String _monthKey(DateTime dt) =>
      '${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}';

  List<TransactionRecord> _monthTransactions(List<TransactionRecord> all) {
    return all
        .where((t) => t.date.year == _selectedMonth.year && t.date.month == _selectedMonth.month)
        .toList();
  }

  String _buildLocalNarrative(
    double income,
    double expenses,
    String topCategory,
    double topCategoryAmt,
    int txCount,
  ) {
    final fmt = NumberFormat.currency(symbol: 'RM ', decimalDigits: 2);
    final label = DateFormat('MMMM yyyy').format(_selectedMonth);
    if (txCount == 0) {
      return 'No transactions recorded for $label yet. Add an expense or income to generate insights.';
    }
    final net = income - expenses;
    final status = net >= 0
        ? 'positive surplus of ${fmt.format(net)}'
        : 'deficit of ${fmt.format(net.abs())}';
    final budgetNote = expenses > widget.monthlyBudget
        ? 'Expenses exceeded your ${fmt.format(widget.monthlyBudget)} monthly budget.'
        : 'Expenses stayed within your ${fmt.format(widget.monthlyBudget)} monthly budget.';
    return 'In $label ($txCount transactions), you earned ${fmt.format(income)} and spent ${fmt.format(expenses)}, ending with a $status. Your largest expense category was $topCategory (${fmt.format(topCategoryAmt)}). $budgetNote';
  }

  Future<void> _generateSummary({bool forceRefresh = false}) async {
    final txProvider = _maybeWatch<TransactionProvider>();
    final extProvider = _maybeWatch<FinWiseExtensionsProvider>();
    final monthTxs = _monthTransactions(txProvider?.transactions ?? const []);

    double income = 0;
    double expenses = 0;
    final catTotals = <String, double>{};
    final payloadTxs = <Map<String, dynamic>>[];

    for (final tx in monthTxs) {
      final effective = (tx.isExpense && extProvider != null)
          ? extProvider.effectiveExpenseAmount(tx)
          : tx.amount;
      final catName = CategoryItem.getById(tx.categoryId).name;
      if (tx.isIncome) {
        income += tx.amount;
      } else {
        expenses += effective;
        catTotals[catName] = (catTotals[catName] ?? 0) + effective;
      }
      payloadTxs.add({
        'title': tx.title,
        'amount': tx.amount,
        'effectiveAmount': effective,
        'type': tx.isIncome ? 'income' : 'expense',
        'category': catName,
        'date': DateFormat('yyyy-MM-dd').format(tx.date),
      });
    }

    String topCat = 'None';
    double topAmt = 0;
    catTotals.forEach((k, v) {
      if (v > topAmt) {
        topAmt = v;
        topCat = k;
      }
    });

    if (monthTxs.isEmpty) {
      setState(() {
        _narrative = _buildLocalNarrative(0, 0, 'None', 0, 0);
        _engineBadge = 'No Data';
      });
      return;
    }

    setState(() => _isLoading = true);
    String narrative;
    String badge;
    try {
      final uri = Uri.parse('${SupabaseService.apiBaseUrl}/api/ai-monthly-summary');
      final response = await http
          .post(
            uri,
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'month': _monthKey(_selectedMonth),
              'transactions': payloadTxs,
              'monthlyBudget': widget.monthlyBudget,
              'currency': 'RM',
              'forceRefresh': forceRefresh,
            }),
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map && decoded['success'] == true && (decoded['narrative'] ?? '').toString().trim().isNotEmpty) {
          narrative = decoded['narrative'].toString().trim();
          final source = (decoded['source'] ?? '').toString();
          badge = source == 'gemini'
              ? (decoded['engine'] ?? 'Gemini AI').toString()
              : 'Smart Summary';
        } else {
          narrative = _buildLocalNarrative(income, expenses, topCat, topAmt, monthTxs.length);
          badge = 'Smart Summary';
        }
      } else {
        narrative = _buildLocalNarrative(income, expenses, topCat, topAmt, monthTxs.length);
        badge = 'Smart Summary';
      }
    } catch (_) {
      narrative = _buildLocalNarrative(income, expenses, topCat, topAmt, monthTxs.length);
      badge = 'Offline Summary';
    }

    if (!mounted) return;
    setState(() {
      _narrative = narrative;
      _engineBadge = badge;
      _isLoading = false;
    });
  }

  void _shiftMonth(int delta) {
    setState(() {
      _selectedMonth = DateTime(_selectedMonth.year, _selectedMonth.month + delta);
      _narrative = null;
      _engineBadge = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final txProvider = _maybeWatch<TransactionProvider>();
    final extProvider = _maybeWatch<FinWiseExtensionsProvider>();
    final monthTxs = _monthTransactions(txProvider?.transactions ?? const []);
    final fmt = NumberFormat.currency(symbol: 'RM ', decimalDigits: 2);

    double income = 0;
    double expenses = 0;
    for (final tx in monthTxs) {
      if (tx.isIncome) {
        income += tx.amount;
      } else {
        expenses += extProvider != null ? extProvider.effectiveExpenseAmount(tx) : tx.amount;
      }
    }
    final net = income - expenses;

    return Container(
      padding: const EdgeInsets.all(AppTheme.cardPadding),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF131C31) : AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
        border: Border.all(color: isDark ? const Color(0xFF1E293B) : AppColors.borderNeutral),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.summarize_outlined, color: AppColors.primary, size: 20),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'AI Monthly Summary',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () => _shiftMonth(-1),
                icon: const Icon(Icons.chevron_left, size: 20),
              ),
              Text(
                DateFormat('MMM yyyy').format(_selectedMonth),
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () => _shiftMonth(1),
                icon: const Icon(Icons.chevron_right, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: _MiniMetric(label: 'Income', value: fmt.format(income), color: AppColors.secondary)),
              const SizedBox(width: 8),
              Expanded(child: _MiniMetric(label: 'Expenses', value: fmt.format(expenses), color: AppColors.alertCoral)),
              const SizedBox(width: 8),
              Expanded(
                child: _MiniMetric(
                  label: 'Net',
                  value: fmt.format(net),
                  color: net >= 0 ? AppColors.primary : AppColors.alertCoral,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_narrative != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : AppColors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_engineBadge != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 6),
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        _engineBadge!,
                        style: const TextStyle(fontSize: 9.5, fontWeight: FontWeight.w700, color: AppColors.primary),
                      ),
                    ),
                  Text(
                    _narrative!,
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.45,
                      color: isDark ? const Color(0xFFE2E8F0) : AppColors.onSurface,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _isLoading ? null : () => _generateSummary(forceRefresh: _narrative != null),
              icon: _isLoading
                  ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.auto_awesome, size: 16),
              label: Text(_isLoading ? 'Generating...' : (_narrative == null ? 'Generate AI Monthly Summary' : 'Refresh Summary')),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniMetric extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MiniMetric({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: color)),
          ),
        ],
      ),
    );
  }
}
