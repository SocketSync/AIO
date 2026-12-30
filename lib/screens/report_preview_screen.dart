import 'dart:convert';
import 'dart:typed_data';
import 'package:file_saver/file_saver.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/category_item.dart';
import '../models/transaction_record.dart';
import '../providers/savings_goal_provider.dart';
import '../providers/transaction_provider.dart';
import '../services/financial_data_exporter.dart';
import '../services/pdf_monthly_report_generator.dart';
import '../theme/app_theme.dart';
import '../widgets/responsive_page_container.dart';

/// Unified Report Preview & Multi-Format Export screen (CSV / JSON / Markdown / PDF)
/// with preset and custom date-range filtering.
class ReportPreviewScreen extends StatefulWidget {
  const ReportPreviewScreen({super.key});

  @override
  State<ReportPreviewScreen> createState() => _ReportPreviewScreenState();
}

class _ReportPreviewScreenState extends State<ReportPreviewScreen> {
  String _preset = 'this_month'; // this_month | last_month | last_3m | all | custom
  DateTimeRange? _customRange;
  TransactionType? _typeFilter;
  bool _isExporting = false;

  T? _maybeWatch<T>() {
    try {
      return Provider.of<T>(context);
    } catch (_) {
      return null;
    }
  }

  DateTimeRange? _resolveRange() {
    final now = DateTime.now();
    switch (_preset) {
      case 'this_month':
        return DateTimeRange(
          start: DateTime(now.year, now.month, 1),
          end: DateTime(now.year, now.month + 1, 0, 23, 59, 59),
        );
      case 'last_month':
        return DateTimeRange(
          start: DateTime(now.year, now.month - 1, 1),
          end: DateTime(now.year, now.month, 0, 23, 59, 59),
        );
      case 'last_3m':
        return DateTimeRange(
          start: DateTime(now.year, now.month - 2, 1),
          end: DateTime(now.year, now.month + 1, 0, 23, 59, 59),
        );
      case 'custom':
        return _customRange;
      case 'all':
      default:
        return null;
    }
  }

  FinancialExportFilter _buildFilter() {
    final range = _resolveRange();
    return FinancialExportFilter(
      startDate: range?.start,
      endDate: range == null
          ? null
          : DateTime(range.end.year, range.end.month, range.end.day, 23, 59, 59),
      type: _typeFilter,
    );
  }

  Future<void> _pickCustomRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 1, 12, 31),
      initialDateRange: _customRange ??
          DateTimeRange(
            start: DateTime(now.year, now.month, 1),
            end: now,
          ),
    );
    if (picked != null && mounted) {
      setState(() {
        _customRange = picked;
        _preset = 'custom';
      });
    }
  }

  Future<void> _export(String format) async {
    final txProvider = _maybeWatch<TransactionProvider>();
    final goalProvider = _maybeWatch<SavingsGoalProvider>();
    final allTxs = txProvider?.transactions ?? const [];
    final goals = goalProvider?.goals ?? const [];
    final filter = _buildFilter();
    final stamp = DateFormat('yyyyMMdd').format(DateTime.now());

    setState(() => _isExporting = true);
    try {
      Uint8List bytes;
      String fileName;
      MimeType mimeType;
      String ext;

      if (format == 'csv') {
        final csv = FinancialDataExporter.exportTransactionsCsv(allTxs, filter: filter);
        bytes = Uint8List.fromList(utf8.encode(csv));
        fileName = 'finwise_report_$stamp';
        ext = 'csv';
        mimeType = MimeType.csv;
      } else if (format == 'json') {
        final jsonStr = FinancialDataExporter.exportFullJson(
          transactions: allTxs,
          savingsGoals: goals,
          filter: filter,
        );
        bytes = Uint8List.fromList(utf8.encode(jsonStr));
        fileName = 'finwise_report_$stamp';
        ext = 'json';
        mimeType = MimeType.json;
      } else if (format == 'md') {
        final md = FinancialDataExporter.exportMarkdownDigest(
          transactions: allTxs,
          savingsGoals: goals,
          filter: filter,
        );
        bytes = Uint8List.fromList(utf8.encode(md));
        fileName = 'finwise_report_$stamp';
        ext = 'md';
        mimeType = MimeType.text;
      } else {
        final range = _resolveRange();
        final target = range?.start ?? DateTime.now();
        bytes = PdfMonthlyReportGenerator.generateMonthlyPdf(
          transactions: FinancialDataExporter.filterTransactions(allTxs, filter: filter),
          year: target.year,
          month: target.month,
        );
        fileName = 'finwise_statement_${target.year}_${target.month.toString().padLeft(2, '0')}';
        ext = 'pdf';
        mimeType = MimeType.pdf;
      }

      await FileSaver.instance.saveFile(
        name: fileName,
        bytes: bytes,
        fileExtension: ext,
        mimeType: mimeType,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Exported $fileName.$ext'), backgroundColor: AppColors.secondary),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Export failed: $e'), backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final txProvider = _maybeWatch<TransactionProvider>();
    final allTxs = txProvider?.transactions ?? const [];
    final filter = _buildFilter();
    final rows = FinancialDataExporter.filterTransactions(allTxs, filter: filter);
    final fmt = NumberFormat.currency(symbol: 'RM ', decimalDigits: 2);

    double income = 0;
    double expenses = 0;
    final catTotals = <String, double>{};
    for (final tx in rows) {
      if (tx.isIncome) {
        income += tx.amount;
      } else {
        expenses += tx.amount;
        final name = CategoryItem.getById(tx.categoryId).name;
        catTotals[name] = (catTotals[name] ?? 0) + tx.amount;
      }
    }
    final net = income - expenses;
    final savingsRate = income > 0 ? ((net / income) * 100).clamp(-100.0, 100.0) : 0.0;
    final topCats = catTotals.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    final range = _resolveRange();
    final rangeLabel = range == null
        ? 'All Time'
        : '${DateFormat('MMM d, yyyy').format(range.start)} – ${DateFormat('MMM d, yyyy').format(range.end)}';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Report Preview & Export', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
      ),
      body: SafeArea(
        child: ResponsivePageContainer(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Date Range Preset Chips
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  _presetChip('this_month', 'This Month'),
                  _presetChip('last_month', 'Last Month'),
                  _presetChip('last_3m', 'Last 3 Months'),
                  _presetChip('all', 'All Time'),
                  ActionChip(
                    avatar: const Icon(Icons.date_range, size: 15),
                    label: Text(_preset == 'custom' && _customRange != null ? rangeLabel : 'Custom'),
                    onPressed: _pickCustomRange,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Type Filter
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected: _typeFilter == null,
                    onSelected: (_) => setState(() => _typeFilter = null),
                  ),
                  ChoiceChip(
                    label: const Text('Expenses'),
                    selected: _typeFilter == TransactionType.expense,
                    onSelected: (_) => setState(() => _typeFilter = TransactionType.expense),
                  ),
                  ChoiceChip(
                    label: const Text('Income'),
                    selected: _typeFilter == TransactionType.income,
                    onSelected: (_) => setState(() => _typeFilter = TransactionType.income),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Export Buttons
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    onPressed: _isExporting ? null : () => _export('pdf'),
                    icon: const Icon(Icons.picture_as_pdf_outlined, size: 17),
                    label: const Text('PDF'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _isExporting ? null : () => _export('csv'),
                    icon: const Icon(Icons.table_chart_outlined, size: 17),
                    label: const Text('CSV'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _isExporting ? null : () => _export('json'),
                    icon: const Icon(Icons.code, size: 17),
                    label: const Text('JSON'),
                  ),
                  OutlinedButton.icon(
                    onPressed: _isExporting ? null : () => _export('md'),
                    icon: const Icon(Icons.description_outlined, size: 17),
                    label: const Text('Markdown'),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Financial Statement Preview Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF131C31) : AppColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                  border: Border.all(color: isDark ? const Color(0xFF1E293B) : AppColors.borderNeutral),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('FinWise Financial Statement', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 2),
                    Text('$rangeLabel · ${rows.length} transactions', style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(child: _StatTile(label: 'Income', value: fmt.format(income), color: AppColors.secondary)),
                        const SizedBox(width: 8),
                        Expanded(child: _StatTile(label: 'Expenses', value: fmt.format(expenses), color: AppColors.alertCoral)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(child: _StatTile(label: 'Net Balance', value: fmt.format(net), color: AppColors.primary)),
                        const SizedBox(width: 8),
                        Expanded(child: _StatTile(label: 'Savings Rate', value: '${savingsRate.toStringAsFixed(1)}%', color: AppColors.secondary)),
                      ],
                    ),
                    if (topCats.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      const Text('Top Expense Categories', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      ...topCats.take(5).map((entry) {
                        final ratio = expenses > 0 ? (entry.value / expenses).clamp(0.0, 1.0) : 0.0;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(entry.key, style: const TextStyle(fontSize: 12)),
                                  Text(fmt.format(entry.value), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                ],
                              ),
                              const SizedBox(height: 3),
                              LinearProgressIndicator(value: ratio, minHeight: 6, borderRadius: BorderRadius.circular(4)),
                            ],
                          ),
                        );
                      }),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Transaction Preview List
              const Text('Transactions Included', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              if (rows.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(child: Text('No transactions match this range.', style: TextStyle(color: AppColors.textMuted))),
                )
              else
                ...rows.reversed.take(30).map((tx) {
                  final isInc = tx.isIncome;
                  return ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: Text(tx.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text('${CategoryItem.getById(tx.categoryId).name} · ${DateFormat('MMM d, yyyy').format(tx.date)}', style: const TextStyle(fontSize: 11)),
                    trailing: Text(
                      '${isInc ? '+' : '-'}${fmt.format(tx.amount)}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: isInc ? AppColors.secondary : AppColors.onSurface,
                      ),
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _presetChip(String key, String label) {
    return ChoiceChip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      selected: _preset == key,
      onSelected: (_) => setState(() => _preset = key),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatTile({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color)),
          ),
        ],
      ),
    );
  }
}
