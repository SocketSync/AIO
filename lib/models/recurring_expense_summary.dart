import 'transaction_record.dart';

/// Represents a single detected recurring expense or commitment.
class RecurringExpenseItem {
  final String merchantKey;
  final String displayTitle;
  final String categoryId;
  final double averageMonthlyAmount;
  final double annualizedAmount;
  final int monthCount;
  final DateTime lastChargedDate;
  final DateTime nextExpectedDate;

  const RecurringExpenseItem({
    required this.merchantKey,
    required this.displayTitle,
    required this.categoryId,
    required this.averageMonthlyAmount,
    required this.annualizedAmount,
    required this.monthCount,
    required this.lastChargedDate,
    required this.nextExpectedDate,
  });
}

/// Aggregated recurring expense metrics for the user's ledger.
class RecurringExpenseSummary {
  final List<RecurringExpenseItem> items;
  final double totalMonthlyRecurring;
  final double totalAnnualizedRecurring;
  final double recurringSharePercent;
  final double referenceTotalExpenses;

  const RecurringExpenseSummary({
    required this.items,
    required this.totalMonthlyRecurring,
    required this.totalAnnualizedRecurring,
    required this.recurringSharePercent,
    required this.referenceTotalExpenses,
  });

  bool get hasRecurring => items.isNotEmpty;
}

/// Pure recurring expense detection and aggregation engine (AIO-228).
class RecurringExpenseAnalyzer {
  static final RegExp _recurringKeywordRe = RegExp(
    r'\b(rent|sewa|tnb|syabas|indah water|unifi|maxis|celcom|digi|umobile|time fibre|netflix|spotify|icloud|youtube|chatgpt|gym|fitness|insurance|takaful|astro|coway|cuckoo|wifi|internet|broadband|electric|water bill|phone bill)\b',
    caseSensitive: false,
  );

  static String normalizeMerchant(String rawTitle) {
    final cleaned = TransactionRecord.stripAccountTag(rawTitle)
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return cleaned.isEmpty ? 'unnamed expense' : cleaned;
  }

  static double _round2(double v) => (v * 100).round() / 100.0;

  static DateTime _addOneMonth(DateTime d) {
    final nextMonth = d.month == 12 ? 1 : d.month + 1;
    final nextYear = d.month == 12 ? d.year + 1 : d.year;
    final lastDay = DateTime(nextYear, nextMonth + 1, 0).day;
    final clampedDay = d.day > lastDay ? lastDay : d.day;
    return DateTime(nextYear, nextMonth, clampedDay);
  }

  /// Detects recurring expenses appearing across 2+ distinct calendar months
  /// OR matching utility/bill/subscription patterns in liquid cash expenses.
  static RecurringExpenseSummary analyze(
    List<TransactionRecord> transactions, {
    DateTime? referenceMonth,
  }) {
    final liquidExpenses = transactions
        .where((t) => t.isExpense && t.isLiquidLedgerTransaction && t.amount > 0)
        .toList();

    if (liquidExpenses.isEmpty) {
      return const RecurringExpenseSummary(
        items: <RecurringExpenseItem>[],
        totalMonthlyRecurring: 0,
        totalAnnualizedRecurring: 0,
        recurringSharePercent: 0,
        referenceTotalExpenses: 0,
      );
    }

    final grouped = <String, List<TransactionRecord>>{};
    for (final tx in liquidExpenses) {
      final key = normalizeMerchant(tx.title);
      grouped.putIfAbsent(key, () => <TransactionRecord>[]).add(tx);
    }

    final detected = <RecurringExpenseItem>[];
    for (final entry in grouped.entries) {
      final rows = entry.value..sort((a, b) => a.date.compareTo(b.date));
      final distinctMonths = rows
          .map((r) => '${r.date.year}-${r.date.month.toString().padLeft(2, '0')}')
          .toSet();
      final latest = rows.last;
      final isExplicitBill = latest.categoryId == 'bills_utilities' ||
          _recurringKeywordRe.hasMatch(latest.title);

      if (distinctMonths.length >= 2 || isExplicitBill) {
        final totalAmt = rows.fold<double>(0, (s, r) => s + r.amount);
        final monthCount = distinctMonths.length;
        final avgMonthly = _round2(totalAmt / monthCount);
        final cleanTitle = TransactionRecord.stripAccountTag(latest.title).trim();
        detected.add(
          RecurringExpenseItem(
            merchantKey: entry.key,
            displayTitle: cleanTitle.isEmpty ? 'Recurring Bill' : cleanTitle,
            categoryId: latest.categoryId,
            averageMonthlyAmount: avgMonthly,
            annualizedAmount: _round2(avgMonthly * 12),
            monthCount: monthCount,
            lastChargedDate: latest.date,
            nextExpectedDate: _addOneMonth(latest.date),
          ),
        );
      }
    }

    detected.sort((a, b) => b.averageMonthlyAmount.compareTo(a.averageMonthlyAmount));

    final monthlyTotal = _round2(
      detected.fold<double>(0, (sum, item) => sum + item.averageMonthlyAmount),
    );
    final annualizedTotal = _round2(monthlyTotal * 12);

    final ref = referenceMonth ?? DateTime.now();
    final refMonthExpenses = liquidExpenses
        .where((t) => t.date.year == ref.year && t.date.month == ref.month)
        .fold<double>(0, (s, t) => s + t.amount);
    final denom = refMonthExpenses > 0
        ? refMonthExpenses
        : liquidExpenses.fold<double>(0, (s, t) => s + t.amount);
    final sharePct = denom > 0
        ? _round2(((monthlyTotal / denom) * 100).clamp(0.0, 100.0))
        : 0.0;

    return RecurringExpenseSummary(
      items: detected,
      totalMonthlyRecurring: monthlyTotal,
      totalAnnualizedRecurring: annualizedTotal,
      recurringSharePercent: sharePct,
      referenceTotalExpenses: _round2(denom),
    );
  }
}
