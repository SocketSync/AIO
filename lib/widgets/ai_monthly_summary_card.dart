import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/category_item.dart';
import '../models/transaction_record.dart';
import '../providers/finwise_extensions_provider.dart';
import '../providers/profile_provider.dart';
import '../providers/transaction_provider.dart';
import '../services/supabase_service.dart';
import '../theme/app_theme.dart';
import '../utils/api_http_client.dart';

/// Parsed structured narrative returned by `/api/ai-monthly-summary`.
class MonthlySummaryNarrative {
  final String headline;
  final String summary;
  final List<String> highlights;
  final String actionTip;

  const MonthlySummaryNarrative({
    required this.headline,
    required this.summary,
    this.highlights = const [],
    this.actionTip = '',
  });

  factory MonthlySummaryNarrative.fromDynamic(dynamic raw) {
    if (raw is Map) {
      final rawHighlights = raw['highlights'];
      final highlights = rawHighlights is List
          ? rawHighlights
              .map((e) => e.toString().trim())
              .where((e) => e.isNotEmpty)
              .toList()
          : const <String>[];
      return MonthlySummaryNarrative(
        headline: (raw['headline'] ?? 'Monthly Financial Summary').toString().trim(),
        summary: (raw['summary'] ?? '').toString().trim(),
        highlights: highlights,
        actionTip: (raw['actionTip'] ?? '').toString().trim(),
      );
    }
    return MonthlySummaryNarrative(
      headline: 'Monthly Financial Summary',
      summary: (raw ?? '').toString().trim(),
    );
  }
}

/// Executive AI monthly financial summary card wired to `/api/ai-monthly-summary`
/// with structured narrative rendering and deterministic offline fallback.
class AiMonthlySummaryCard extends StatefulWidget {
  final double? monthlyBudget;
  final MonthlySummaryNarrative? initialNarrative;

  const AiMonthlySummaryCard({
    super.key,
    this.monthlyBudget,
    this.initialNarrative,
  });

  @override
  State<AiMonthlySummaryCard> createState() => _AiMonthlySummaryCardState();
}

class _AiMonthlySummaryCardState extends State<AiMonthlySummaryCard> {
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);
  bool _isLoading = false;
  MonthlySummaryNarrative? _narrative;
  String? _engineBadge;

  @override
  void initState() {
    super.initState();
    _narrative = widget.initialNarrative;
  }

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

  double get _effectiveMonthlyBudget {
    final override = widget.monthlyBudget;
    if (override != null && override > 0) return override;
    final profileBudget = _maybeWatch<ProfileProvider>()?.monthlyBudget;
    if (profileBudget != null && profileBudget > 0) return profileBudget;
    return 2500.0;
  }

  MonthlySummaryNarrative _buildLocalNarrative(
    double income,
    double expenses,
    String topCategory,
    double topCategoryAmt,
    int txCount,
  ) {
    final fmt = NumberFormat.currency(symbol: 'RM ', decimalDigits: 2);
    final label = DateFormat('MMMM yyyy').format(_selectedMonth);
    if (txCount == 0) {
      return MonthlySummaryNarrative(
        headline: 'No Activity in $label',
        summary: 'No transactions recorded for $label yet. Add an expense or income to generate insights.',
      );
    }
    final budget = _effectiveMonthlyBudget;
    final net = income - expenses;
    final status = net >= 0
        ? 'positive surplus of ${fmt.format(net)}'
        : 'deficit of ${fmt.format(net.abs())}';
    final withinBudget = expenses <= budget;
    return MonthlySummaryNarrative(
      headline: withinBudget ? '$label On Track' : '$label Over Budget',
      summary:
          'In $label ($txCount transactions), you earned ${fmt.format(income)} and spent ${fmt.format(expenses)}, ending with a $status.',
      highlights: [
        'Top expense category: $topCategory (${fmt.format(topCategoryAmt)})',
        withinBudget
            ? 'Within ${fmt.format(budget)} monthly budget'
            : 'Exceeded ${fmt.format(budget)} monthly budget',
      ],
      actionTip: withinBudget
          ? 'Consider moving part of your surplus toward an active savings goal.'
          : 'Trim discretionary spend in $topCategory to get back within budget.',
    );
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
    final client = createApiHttpClient();
    MonthlySummaryNarrative narrative;
    String badge;
    try {
      final uri = Uri.parse('${SupabaseService.apiBaseUrl}/api/ai-monthly-summary');
      final response = await client
          .post(
            uri,
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({
              'month': _monthKey(_selectedMonth),
              'transactions': payloadTxs,
              'monthlyBudget': _effectiveMonthlyBudget,
              'currency': 'RM',
              'forceRefresh': forceRefresh,
            }),
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map && decoded['success'] == true && decoded['narrative'] != null) {
          narrative = MonthlySummaryNarrative.fromDynamic(decoded['narrative']);
          final source = (decoded['source'] ?? '').toString();
          badge = source == 'gemini'
              ? (decoded['engine'] ?? 'Gemini Flash-Lite').toString()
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
    } finally {
      client.close();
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
                    _narrative!.headline,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w800,
                      color: isDark ? const Color(0xFFF8FAFC) : AppColors.onSurface,
                    ),
                  ),
                  if (_narrative!.summary.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      _narrative!.summary,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.45,
                        color: isDark ? const Color(0xFFE2E8F0) : AppColors.onSurface,
                      ),
                    ),
                  ],
                  if (_narrative!.highlights.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    ..._narrative!.highlights.map(
                      (h) => Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('• ', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.primary)),
                            Expanded(
                              child: Text(
                                h,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark ? const Color(0xFFCBD5E1) : AppColors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                  if (_narrative!.actionTip.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                      decoration: BoxDecoration(
                        color: AppColors.secondary.withValues(alpha: isDark ? 0.18 : 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Tip: ${_narrative!.actionTip}',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppColors.secondaryFixed : AppColors.secondary,
                        ),
                      ),
                    ),
                  ],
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
