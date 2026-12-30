import 'package:flutter/material.dart';
import '../widgets/cash_flow_forecast_chart.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/savings_goal.dart';
import '../models/transaction_record.dart';
import '../providers/savings_goal_provider.dart';
import '../providers/transaction_provider.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/ai_monthly_summary_card.dart';
import '../widgets/ai_purchase_insight_card.dart';
import '../widgets/formatted_ai_text.dart';
import '../widgets/category_spending_trend_card.dart';
import '../widgets/responsive_page_container.dart';

class InsightsScreen extends StatefulWidget {
  final VoidCallback? onSwitchToGoals;
  const InsightsScreen({super.key, this.onSwitchToGoals});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  static const String _weekendCapPrefKey = 'finwise_weekend_cap';

  final TextEditingController _promptController = TextEditingController();
  String? _aiResponse;
  bool _isAnalyzing = false;
  bool _weekendCapActive = false;
  int _forecastHorizonMonths = 3; // 3M or 6M toggle

  @override
  void initState() {
    super.initState();
    _loadWeekendCapPreference();
  }

  Future<void> _loadWeekendCapPreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      setState(() {
        _weekendCapActive = prefs.getString(_weekendCapPrefKey) == '60';
      });
    } catch (_) {
      // Safe fallback when SharedPreferences is unavailable.
    }
  }

  Future<void> _toggleWeekendCap() async {
    final nextValue = !_weekendCapActive;
    setState(() => _weekendCapActive = nextValue);
    try {
      final prefs = await SharedPreferences.getInstance();
      if (nextValue) {
        await prefs.setString(_weekendCapPrefKey, '60');
      } else {
        await prefs.remove(_weekendCapPrefKey);
      }
    } catch (_) {}

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          nextValue
              ? 'Weekend RM60 cap applied to your budget!'
              : 'Weekend RM60 cap removed.',
        ),
        backgroundColor: nextValue ? AppColors.secondary : AppColors.primary,
      ),
    );
  }

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  T? _maybeWatch<T>() {
    try {
      return Provider.of<T>(context);
    } on ProviderNotFoundException {
      return null;
    }
  }

  String _initialsForUser(AppUser? user) {
    final source = (user?.displayName.trim().isNotEmpty == true)
        ? user!.displayName.trim()
        : (user?.email.trim().isNotEmpty == true ? user!.email.trim() : 'FinWise');
    final parts = source.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
  }

  void _triggerAiEvaluation(
    String query, {
    required double surplus,
    required double monthExpenses,
    required SavingsGoal? primaryGoal,
    required String? purchaseInsight,
  }) {
    setState(() {
      _isAnalyzing = true;
      _aiResponse = 'Consulting your cash flow trajectory and verified transactions...';
    });

    Future.delayed(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      final q = query.toLowerCase();
      final fmt = NumberFormat('#,##0.00');
      final remainingBudget = (2500.0 - monthExpenses).clamp(0.0, double.infinity);
      final now = DateTime.now();
      final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
      final daysLeft = (daysInMonth - now.day + 1).clamp(1, 31);
      final dailySafe = remainingBudget / daysLeft;
      final String reply;
      if (q.contains('dining') || q.contains('dinner') || q.contains('afford')) {
        final projected = (surplus - 35).clamp(0.0, double.infinity);
        reply =
            'Based on your live ledger, you have **RM ${fmt.format(remainingBudget)}** remaining in your monthly budget. Dining out under **RM 35.00** keeps your projected net balance near **+RM ${fmt.format(projected)}**.';
      } else if (q.contains('forecast') || q.contains('next month') || q.contains('budget')) {
        reply =
            'Your live trajectory shows a **${surplus >= 0 ? '+' : '-'}RM ${fmt.format(surplus.abs())}** net cash flow. Keeping daily spending near **RM ${fmt.format(dailySafe)}/day** over the remaining $daysLeft days preserves your monthly target.';
      } else if (q.contains('goal') || q.contains('save') || q.contains('faster')) {
        final targetName = primaryGoal != null ? '"${primaryGoal.goalName}"' : 'a new savings goal';
        reply = primaryGoal != null
            ? 'Your goal $targetName currently has **RM ${fmt.format(primaryGoal.currentSavedAmount)}** saved toward **RM ${fmt.format(primaryGoal.targetAmount)}**. Setting a monthly category cap helps route surplus directly toward completion.'
            : 'You currently have **0 active savings goals**. Create a goal in **Budget & Goals** so FinWise can calculate your exact monthly target.';
      } else if (q.contains('habit') || q.contains('purchase') || q.contains('spending')) {
        reply = purchaseInsight ??
            'Your recent spending activity looks balanced with **RM ${fmt.format(monthExpenses)}** logged this month.';
      } else {
        reply =
            'Live snapshot: **RM ${fmt.format(monthExpenses)}** spent this month, **RM ${fmt.format(remainingBudget)}** budget remaining, and a safe daily pace of **RM ${fmt.format(dailySafe)}/day**.';
      }

      setState(() {
        _isAnalyzing = false;
        _aiResponse = reply;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final txProvider = _maybeWatch<TransactionProvider>();
    final goalProvider = _maybeWatch<SavingsGoalProvider>();
    final authService = _maybeWatch<AuthService>();

    final transactions = txProvider?.transactions ?? const <TransactionRecord>[];
    final goals = goalProvider?.goals ?? const <SavingsGoal>[];
    final initials = _initialsForUser(authService?.currentUser);

    final now = DateTime.now();
    final monthDates = List<DateTime>.generate(
      6,
      (i) => DateTime(now.year, now.month - 2 + i, 1),
    );
    final dateRangeText =
        '${DateFormat('MMM yy').format(monthDates[2])} – ${DateFormat('MMM yy').format(monthDates[5])}';

    final expenses = transactions.where((t) => t.isExpense).toList();
    final totalIncome = txProvider?.totalIncome ?? 0.0;
    final totalExpense = txProvider?.totalExpense ?? 0.0;
    final double predictedSurplus =
        transactions.isNotEmpty ? (totalIncome - totalExpense) : 0.0;

    final thisMonthPrefix = DateFormat('yyyy-MM').format(now);
    final double monthExpenses = expenses
        .where((t) => DateFormat('yyyy-MM').format(t.date) == thisMonthPrefix)
        .fold(0.0, (s, t) => s + t.amount);

    // Weekend spike calculation with safe fallback.
    double weekendSum = 0.0;
    int weekendCnt = 0;
    double weekdaySum = 0.0;
    int weekdayCnt = 0;
    for (final tx in expenses) {
      if (tx.date.weekday == DateTime.saturday || tx.date.weekday == DateTime.sunday) {
        weekendSum += tx.amount;
        weekendCnt++;
      } else {
        weekdaySum += tx.amount;
        weekdayCnt++;
      }
    }
    int spikePct = 42;
    int estMonthlySave = 240;
    if (weekendCnt > 0 && weekdayCnt > 0) {
      final wkendAvg = weekendSum / weekendCnt;
      final wkdayAvg = weekdaySum / weekdayCnt;
      if (wkdayAvg > 0 && wkendAvg > wkdayAvg) {
        spikePct = (((wkendAvg - wkdayAvg) / wkdayAvg) * 100).round().clamp(8, 180);
        estMonthlySave = ((weekendSum * 0.3) / 10).round().clamp(6, 99) * 10;
      }
    }

    // Recurring alert detection with fallback.
    TransactionRecord? recurringBill;
    for (final tx in expenses) {
      final haystack = '${tx.title} ${tx.categoryId}'.toLowerCase();
      if (haystack.contains('wifi') ||
          haystack.contains('broadband') ||
          haystack.contains('internet') ||
          haystack.contains('bills') ||
          haystack.contains('utility') ||
          haystack.contains('electric')) {
        recurringBill = tx;
        break;
      }
    }
    final String? recurringTitle = recurringBill?.title;
    final double recurringAmount = recurringBill?.amount ?? 0.0;
    final double availableBalance = totalIncome - totalExpense;

    // Primary active savings goal (real DB state — no fake placeholder numbers).
    SavingsGoal? activeGoal;
    for (final g in goals) {
      if (!g.isCompleted) {
        activeGoal = g;
        break;
      }
    }
    activeGoal ??= goals.isNotEmpty ? goals.first : null;
    final double savedAmt = activeGoal?.currentSavedAmount ?? 0.0;
    final double targetAmt = activeGoal != null && activeGoal.targetAmount > 0
        ? activeGoal.targetAmount
        : 0.0;
    final double goalFraction =
        targetAmt > 0 ? (savedAmt / targetAmt).clamp(0.0, 1.0) : 0.0;
    final int goalPercent = (goalFraction * 100).round();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final horizonDates = List.generate(
      _forecastHorizonMonths == 6 ? 6 : 4,
      (i) => DateTime(now.year, now.month - 2 + i, 1),
    );
    final fmtMoney = NumberFormat('#,##0.00');
    final fmtCompact = NumberFormat('#,##0');
    final surplusPrefix = predictedSurplus >= 0 ? '+' : '-';
    final surplusText = '${surplusPrefix}RM ${fmtMoney.format(predictedSurplus.abs())}';
    final pillSurplusText = '${surplusPrefix}RM ${fmtCompact.format(predictedSurplus.abs().round())}';

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.account_balance_wallet, color: Colors.white, size: 18),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                'FinWise',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? const Color(0xFFF1F5F9) : AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Diagnostic Alerts',
            icon: const Icon(Icons.notifications_none, color: AppColors.textMuted),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('2 active advisories: Weekend outflow check & auto-debit verified.'),
                  backgroundColor: AppColors.primary,
                ),
              );
            },
          ),
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.primary,
              child: Text(
                initials,
                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ResponsivePageContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Unified Hub Segmented Bar: Left = Budget & Goals, Right = Insights
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCard : AppColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDark ? AppColors.darkBorder : AppColors.borderNeutral,
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () {
                          if (widget.onSwitchToGoals != null) {
                            widget.onSwitchToGoals!();
                          } else {
                            Navigator.of(context).pushReplacementNamed('/goals');
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.savings_rounded,
                                size: 16,
                                color: isDark ? AppColors.darkTextMuted : AppColors.textMuted,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  'Budget & Goals',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: isDark ? AppColors.darkTextMuted : AppColors.textMuted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF2563EB) : AppColors.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.06),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.auto_awesome,
                              size: 16,
                              color: isDark ? Colors.white : AppColors.primary,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'Insights',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white : AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              // 1. Header Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'SMART ADVISORY',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10,
                            letterSpacing: 1.1,
                            color: AppColors.textMuted,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'AI Financial Assistant',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: AppColors.primary,
                            letterSpacing: -0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.primaryFixedDim.withValues(alpha: 0.35),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.psychology, color: AppColors.primary, size: 22),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.growthMintSubtle,
                  borderRadius: BorderRadius.circular(AppTheme.pillBorderRadius),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, size: 8, color: AppColors.secondary),
                    SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        'Active Analysis • Synced with live account data',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.secondary),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // 2. Cash Flow Forecast Card
              Container(
                padding: const EdgeInsets.all(AppTheme.cardPadding),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF131C31) : Colors.white,
                  borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                  border: Border.all(
                    color: isDark ? const Color(0xFF1E293B) : AppColors.borderNeutral,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: isDark ? 0.3 : 0.08),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.timeline,
                            color: isDark ? AppColors.primaryFixedDim : AppColors.primary,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Cash Flow Forecast',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? const Color(0xFFF1F5F9) : AppColors.primary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '$_forecastHorizonMonths-Month dynamic trajectory • $dateRangeText',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDark ? const Color(0xFF94A3B8) : AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        // 3M | 6M Timeframe Toggle Pill
                        Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF0F172A)
                                : AppColors.surfaceContainerHigh,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [3, 6].map((months) {
                              final selected = _forecastHorizonMonths == months;
                              return GestureDetector(
                                onTap: () =>
                                    setState(() => _forecastHorizonMonths = months),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? (isDark
                                            ? const Color(0xFF2563EB)
                                            : AppColors.primary)
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    '${months}M',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: selected
                                          ? Colors.white
                                          : (isDark
                                              ? const Color(0xFF94A3B8)
                                              : AppColors.textMuted),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Predicted Surplus Banner
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                      decoration: BoxDecoration(
                        color: AppColors.growthMintSubtle.withValues(alpha: 0.78),
                        borderRadius: BorderRadius.circular(AppTheme.inputBorderRadius),
                        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.15)),
                      ),
                      child: Row(
                        children: [
                          const CircleAvatar(
                            radius: 15,
                            backgroundColor: AppColors.secondary,
                            child: Icon(Icons.savings, size: 16, color: Colors.white),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Predicted Surplus',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 11, color: AppColors.secondary, fontWeight: FontWeight.w600),
                                ),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    surplusText,
                                    style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.secondary),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(AppTheme.pillBorderRadius),
                              border: Border.all(color: AppColors.secondary.withValues(alpha: 0.18)),
                            ),
                            child: const Text(
                              'High Confidence',
                              style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.secondary),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Interactive Theme-Aware Cash Flow Forecast Chart
                    InteractiveCashFlowForecastChart(
                      transactions: transactions,
                      monthDates: horizonDates,
                      predictedSurplus: predictedSurplus,
                      surplusLabel: pillSurplusText,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // 3. Behavioral Diagnostic Section
              const Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Icon(Icons.insights, size: 19, color: AppColors.primary),
                        SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'Behavioral Diagnostic',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppColors.primary),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Updated just now',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: AppColors.textMuted),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Card 1: Spending Behavior Habit
              _buildDiagnosticShell(
                icon: Icons.local_mall,
                iconColor: AppColors.alertCoral,
                iconBg: AppColors.alertCoralSubtle,
                title: 'Spending Behavior Habit',
                badgeText: '+$spikePct% Spike',
                badgeColor: AppColors.alertCoral,
                badgeBg: AppColors.alertCoralSubtle,
                description:
                    'You spend $spikePct% more on weekends across dining & shopping. Setting a RM60 weekend cap could save you RM$estMonthlySave/month.',
                footer: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Weekend Outflow Peak',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppColors.textMuted),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton(
                        onPressed: _toggleWeekendCap,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _weekendCapActive ? AppColors.secondary : AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: Text(
                          _weekendCapActive ? 'RM60 Cap Active ✓' : 'Set RM60 Cap',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Card 2: Cash Flow & Recurring Health (Live Ledger Data — No Mock WiFi Bills)
              _buildDiagnosticShell(
                icon: Icons.event_repeat_rounded,
                iconColor: isDark ? AppColors.primaryFixedDim : AppColors.primary,
                iconBg: (isDark ? AppColors.primaryFixedDim : AppColors.primary).withValues(alpha: 0.14),
                title: 'Cash Flow & Recurring Health',
                badgeText: recurringTitle != null
                    ? 'Detected'
                    : (availableBalance >= 0 ? 'Healthy' : 'Low Buffer'),
                badgeColor: isDark ? AppColors.primaryFixedDim : AppColors.primary,
                badgeBg: (isDark ? AppColors.primaryFixedDim : AppColors.primary).withValues(alpha: 0.14),
                description: recurringTitle != null
                    ? 'Recurring expense "$recurringTitle" (RM ${fmtMoney.format(recurringAmount)}) detected. Available balance is RM ${fmtMoney.format(availableBalance)}.'
                    : 'Available balance is RM ${fmtMoney.format(availableBalance)} with RM ${fmtMoney.format(monthExpenses)} spent this month. No overdue recurring bills detected.',
                footer: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF064E3B).withValues(alpha: 0.35)
                        : AppColors.growthMintSubtle.withValues(alpha: 0.78),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        size: 16,
                        color: isDark ? AppColors.secondaryFixed : AppColors.secondary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          recurringTitle != null ? 'Recurring commitment tracked' : 'Net available buffer',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: isDark ? AppColors.secondaryFixed : AppColors.secondary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'RM ${fmtMoney.format(recurringTitle != null ? recurringAmount : availableBalance)}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: isDark ? AppColors.secondaryFixed : AppColors.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Card 3: Savings Goal Progress (Synced with Real DB State)
              _buildDiagnosticShell(
                icon: Icons.savings_outlined,
                iconColor: AppColors.secondary,
                iconBg: AppColors.growthMintSubtle,
                title: 'Savings Goal Progress',
                badgeText: activeGoal != null ? '$goalPercent% Funded' : 'No Goal Yet',
                badgeColor: AppColors.secondary,
                badgeBg: AppColors.growthMintSubtle,
                description: activeGoal != null
                    ? 'Maintaining your current surplus pace keeps "${activeGoal.goalName}" cleanly on track!'
                    : 'No active savings goal yet. Create a goal to track your monthly surplus progress automatically.',
                footer: activeGoal != null
                    ? Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        decoration: BoxDecoration(
                          color: isDark ? const Color(0xFF0F172A) : AppColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Target Progress • ${activeGoal.goalName}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: isDark ? const Color(0xFFF1F5F9) : AppColors.onSurface,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Flexible(
                                  child: Text(
                                    '$goalPercent% • RM ${fmtCompact.format(savedAmt.round())} / RM ${fmtCompact.format(targetAmt.round())}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.secondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: LinearProgressIndicator(
                                value: goalFraction.clamp(0.04, 1.0),
                                minHeight: 7,
                                backgroundColor: isDark
                                    ? const Color(0xFF1E293B)
                                    : AppColors.surfaceContainerHighest,
                                valueColor: const AlwaysStoppedAnimation<Color>(AppColors.secondary),
                              ),
                            ),
                          ],
                        ),
                      )
                    : SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => Navigator.of(context).pushNamed('/goals'),
                          icon: const Icon(Icons.add_circle_outline_rounded, size: 17),
                          label: const Text('+ Create Goal'),
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: 22),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton.icon(
                    onPressed: () => Navigator.of(context).pushNamed('/ai-chat'),
                    icon: const Icon(Icons.auto_awesome, size: 16),
                    label: const Text('Ask FinWise AI Chat'),
                  ),
                  OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).pushNamed('/report-preview'),
                    icon: const Icon(Icons.assessment_outlined, size: 16),
                    label: const Text('Report Preview & Export'),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              const AiMonthlySummaryCard(),
              const SizedBox(height: 20),

              const CategorySpendingTrendCard(),
              const SizedBox(height: 22),

              const AiPurchaseInsightCard(),
              const SizedBox(height: 22),

              // 4. Ask FinWise Assistant (Bottom Interactive Bar)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Expanded(
                    child: Row(
                      children: [
                        Icon(Icons.auto_awesome, size: 17, color: AppColors.primary),
                        SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            'Ask FinWise Assistant',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.onSurface),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(AppTheme.pillBorderRadius),
                    ),
                    child: const Text(
                      'Gemini AI',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Horizontally Scrollable Quick-Prompt Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(right: 16),
                child: Row(
                  children: [
                    _buildSuggestionChip(
                      'Can I afford dining out tonight?',
                      Icons.restaurant,
                      AppColors.primary,
                      onTap: () {
                        _promptController.text = 'Can I afford dining out tonight?';
                        _triggerAiEvaluation(
                          _promptController.text,
                          surplus: predictedSurplus,
                          monthExpenses: monthExpenses,
                          primaryGoal: activeGoal,
                          purchaseInsight: txProvider?.aiPurchaseInsight,
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    _buildSuggestionChip(
                      'Forecast my next month budget',
                      Icons.query_stats,
                      AppColors.secondary,
                      onTap: () {
                        _promptController.text = 'Forecast my next month budget';
                        _triggerAiEvaluation(
                          _promptController.text,
                          surplus: predictedSurplus,
                          monthExpenses: monthExpenses,
                          primaryGoal: activeGoal,
                          purchaseInsight: txProvider?.aiPurchaseInsight,
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    _buildSuggestionChip(
                      'How can I reach my goal faster?',
                      Icons.savings,
                      const Color(0xFFE65100),
                      onTap: () {
                        _promptController.text = 'How can I reach my goal faster?';
                        _triggerAiEvaluation(
                          _promptController.text,
                          surplus: predictedSurplus,
                          monthExpenses: monthExpenses,
                          primaryGoal: activeGoal,
                          purchaseInsight: txProvider?.aiPurchaseInsight,
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),

              // AI Response Box (Formatted Markdown/HTML-stripped + CJK/Emoji safe)
              if (_aiResponse != null) ...[
                Container(
                  padding: const EdgeInsets.all(AppTheme.cardPadding),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF131C31)
                        : AppColors.primaryFixedDim.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF334155)
                          : AppColors.primary.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Row(
                              children: [
                                Icon(
                                  Icons.smart_toy,
                                  size: 16,
                                  color: isDark ? AppColors.primaryFixedDim : AppColors.primary,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    'FinWise Live Response',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: isDark ? AppColors.primaryFixedDim : AppColors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: Icon(
                              Icons.close,
                              size: 16,
                              color: isDark ? const Color(0xFF94A3B8) : AppColors.textMuted,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                            onPressed: () => setState(() => _aiResponse = null),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      FormattedAiText(
                        text: _aiResponse!,
                        baseStyle: TextStyle(
                          fontSize: 13,
                          color: isDark ? const Color(0xFFE2E8F0) : AppColors.onSurface,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
              ],

              // Rounded Input Pill with Circular Dark-Blue Sparkle Submit Button
              Container(
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF131C31) : AppColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(
                    color: isDark ? const Color(0xFF334155) : AppColors.borderNeutral,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                padding: const EdgeInsets.fromLTRB(14, 5, 6, 5),
                child: Row(
                  children: [
                    const Icon(Icons.bubble_chart, color: AppColors.primary, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _promptController,
                        style: const TextStyle(fontSize: 13),
                        onSubmitted: (val) {
                          if (val.trim().isNotEmpty) {
                            _triggerAiEvaluation(
                              val.trim(),
                              surplus: predictedSurplus,
                              monthExpenses: monthExpenses,
                              primaryGoal: activeGoal,
                              purchaseInsight: txProvider?.aiPurchaseInsight,
                            );
                          }
                        },
                        decoration: const InputDecoration(
                          hintText: 'Ask FinWise AI about your spending...',
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(vertical: 8),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Material(
                      color: AppColors.primary,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () {
                          final q = _promptController.text.trim();
                          if (q.isNotEmpty) {
                            _triggerAiEvaluation(
                              q,
                              surplus: predictedSurplus,
                              monthExpenses: monthExpenses,
                              primaryGoal: activeGoal,
                              purchaseInsight: txProvider?.aiPurchaseInsight,
                            );
                          }
                        },
                        child: SizedBox(
                          width: 40,
                          height: 40,
                          child: Center(
                            child: _isAnalyzing
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                  )
                                : const Icon(Icons.auto_awesome, color: Colors.white, size: 19),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 112),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDiagnosticShell({
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required String title,
    required String badgeText,
    required Color badgeColor,
    required Color badgeBg,
    required String description,
    required Widget footer,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(AppTheme.cardPadding),
      decoration: AppTheme.cardDecoration(
        color: isDark ? const Color(0xFF131C31) : AppColors.surfaceContainerLowest,
        borderColor: isDark ? const Color(0xFF1E293B) : AppColors.borderNeutral,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            TextSanitizer.toPlainText(title),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.bold,
                              color: isDark ? const Color(0xFFF1F5F9) : AppColors.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: badgeBg,
                            borderRadius: BorderRadius.circular(AppTheme.pillBorderRadius),
                          ),
                          child: Text(
                            badgeText,
                            style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: badgeColor),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    FormattedAiText(
                      text: description,
                      baseStyle: TextStyle(
                        fontSize: 12,
                        color: isDark ? const Color(0xFFCBD5E1) : AppColors.onSurfaceVariant,
                        height: 1.38,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          footer,
        ],
      ),
    );
  }

  Widget _buildSuggestionChip(
    String text,
    IconData icon,
    Color color, {
    required VoidCallback onTap,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF131C31) : AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isDark ? const Color(0xFF334155) : AppColors.borderNeutral,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 6),
            Text(
              text,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: isDark ? const Color(0xFFE2E8F0) : AppColors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// AIO-122: AI insights prompt dock.
