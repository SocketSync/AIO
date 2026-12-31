import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';
import '../models/category_item.dart';
import '../models/budget_threshold_alert.dart';
import '../models/savings_goal.dart';
import '../models/transaction_record.dart';
import '../providers/profile_provider.dart';
import '../providers/savings_goal_provider.dart';
import '../providers/transaction_provider.dart';
import '../services/auth_service.dart';
import '../widgets/budget_threshold_banner.dart';
import '../widgets/global_feedback.dart';
import '../widgets/goal_card.dart';
import '../widgets/responsive_page_container.dart';

class BudgetsScreen extends StatefulWidget {
  final int initialTab;
  final VoidCallback? onSwitchToInsights;

  const BudgetsScreen({
    super.key,
    this.initialTab = 0,
    this.onSwitchToInsights,
  });

  @override
  State<BudgetsScreen> createState() => _BudgetsScreenState();
}

class _BudgetsScreenState extends State<BudgetsScreen> {
  static const String _thresholdPrefKey = 'finwise_budget_warning_threshold';
  static const List<double> _thresholdOptions = [75, 80, 85, 90];

  late int _selectedTab;
  String? _loadedGoalsForUser;
  double _warningThresholdPercent = BudgetThresholdEvaluator.defaultWarningThresholdPercent;
  bool _alertBannerDismissed = false;

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab;
    _loadThresholdPreference();
  }

  Future<void> _loadThresholdPreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final saved = prefs.getDouble(_thresholdPrefKey);
      if (!mounted || saved == null) return;
      setState(() => _warningThresholdPercent = saved.clamp(50.0, 99.0));
    } catch (_) {
      // Safe fallback when SharedPreferences is unavailable.
    }
  }

  Future<void> _setWarningThreshold(double value) async {
    setState(() {
      _warningThresholdPercent = value;
      _alertBannerDismissed = false;
    });
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setDouble(_thresholdPrefKey, value);
    } catch (_) {}
  }

  TransactionProvider? _maybeWatchTransactions(BuildContext context) {
    try {
      return Provider.of<TransactionProvider>(context);
    } on ProviderNotFoundException {
      return null;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final userId = context.read<AuthService>().currentUser?.id;
    if (userId == null || userId == _loadedGoalsForUser) return;

    _loadedGoalsForUser = userId;
    final provider = context.read<SavingsGoalProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) provider.fetchGoals(userId);
    });
  }

  TransactionProvider? _maybeWatchTx() {
    try {
      return Provider.of<TransactionProvider>(context);
    } catch (_) {
      return null;
    }
  }

  ProfileProvider? _maybeWatchProfile() {
    try {
      return Provider.of<ProfileProvider>(context);
    } catch (_) {
      return null;
    }
  }

  bool _isDemoUser(AuthService auth) {
    final email = auth.currentUser?.email.toLowerCase().trim() ?? '';
    return email == 'demo@finwise-app.xyz' ||
        auth.currentUser?.id == '00000000-0000-4000-8000-000000000001';
  }

  Future<void> _showEditBudgetDialog(
    BuildContext context, {
    required double currentBudget,
    required String currencySymbol,
    required AuthService auth,
    required ProfileProvider? profileProvider,
  }) async {
    final moneyFmt = NumberFormat('#,##0.00');
    final isDemo = _isDemoUser(auth);

    final updated = await showDialog<double>(
      context: context,
      builder: (_) => _EditMonthlyBudgetDialog(
        currentBudget: currentBudget,
        currencySymbol: currencySymbol,
        isDemo: isDemo,
      ),
    );

    if (updated == null || !context.mounted) return;

    if (profileProvider == null) {
      AppToast.show(
        context,
        'Unable to update budget right now. Please try again.',
        isError: true,
      );
      return;
    }

    final ok = await profileProvider.updateMonthlyBudget(auth, updated);
    if (!context.mounted) return;
    if (ok) {
      AppToast.show(
        context,
        'Monthly budget updated to $currencySymbol ${moneyFmt.format(updated)}',
      );
    } else {
      AppToast.show(
        context,
        profileProvider.errorMessage ?? 'Failed to update monthly budget.',
        isError: true,
      );
    }
  }

  String _initialsFor(AppUser? user) {
    final src = (user?.displayName.trim().isNotEmpty == true)
        ? user!.displayName.trim()
        : (user?.email.trim().isNotEmpty == true ? user!.email.trim() : 'FW');
    final parts = src.split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return parts.first.substring(0, parts.first.length >= 2 ? 2 : 1).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final auth = Provider.of<AuthService>(context);
    final txProvider = _maybeWatchTx();
    final profileProvider = _maybeWatchProfile();
    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final daysLeft = (daysInMonth - now.day + 1).clamp(1, 31);
    final monthPrefix = DateFormat('yyyy-MM').format(now);
    final monthLabel = DateFormat('MMMM yyyy').format(now);
    final moneyFmt = NumberFormat('#,##0.00');

    final monthExpenses = (txProvider?.transactions ?? const <TransactionRecord>[])
        .where((t) => t.isLiquidLedgerTransaction && t.isExpense && DateFormat('yyyy-MM').format(t.date) == monthPrefix)
        .toList();
    final double totalSpent = monthExpenses.fold<double>(0.0, (s, t) => s + t.amount);
    final double profileBudget = profileProvider?.monthlyBudget ?? 0.0;
    final double monthlyLimit = profileBudget > 0 ? profileBudget : 2500.0;
    final String currencySymbol =
        (profileProvider?.currency.isNotEmpty == true)
            ? profileProvider!.currency
            : 'RM';
    final double usedFraction = monthlyLimit > 0 ? (totalSpent / monthlyLimit).clamp(0.0, 1.0) : 0.0;
    final int usedPercent = monthlyLimit > 0 ? ((totalSpent / monthlyLimit) * 100).round() : 0;
    final double remaining = (monthlyLimit - totalSpent).clamp(0.0, double.infinity);
    final double dailySafe = remaining / daysLeft;

    final Map<String, double> catSpendMap = {};
    for (final tx in monthExpenses) {
      catSpendMap[tx.categoryId] = (catSpendMap[tx.categoryId] ?? 0.0) + tx.amount;
    }
    final sortedCategories = catSpendMap.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final bool overBudget = usedPercent > 90;

    final thresholdAlerts = BudgetThresholdEvaluator.evaluate(
      totalSpent: totalSpent,
      monthlyBudget: monthlyLimit,
      warningThresholdPercent: _warningThresholdPercent,
    );
    final exceededCount = thresholdAlerts.where((a) => a.isExceeded).length;
    final approachingCount = thresholdAlerts.where((a) => a.isApproaching).length;
    final statusBadgeText = exceededCount > 0
        ? '$exceededCount Exceeded'
        : approachingCount > 0
            ? '$approachingCount Approaching'
            : 'On Track';
    final statusBadgeColor = exceededCount > 0
        ? AppColors.alertCoral
        : approachingCount > 0
            ? const Color(0xFFD97706)
            : (isDark ? AppColors.secondaryFixed : AppColors.secondary);
    final statusBadgeBg = exceededCount > 0
        ? AppColors.alertCoralSubtle
        : approachingCount > 0
            ? (isDark ? const Color(0xFF78350F).withValues(alpha: 0.45) : const Color(0xFFFEF3C7))
            : (isDark ? const Color(0xFF064E3B).withValues(alpha: 0.5) : AppColors.growthMintSubtle);
    final statusBadgeIcon = exceededCount > 0
        ? Icons.error_outline
        : approachingCount > 0
            ? Icons.warning_amber_rounded
            : Icons.check_circle_outline;

    final cardBg = isDark ? AppColors.darkCard : AppColors.surfaceContainerLowest;
    final cardBorder = isDark ? AppColors.darkBorder : AppColors.borderNeutral;
    final titleColor = isDark ? AppColors.darkTextPrimary : AppColors.onSurface;
    final mutedColor = isDark ? AppColors.darkTextMuted : AppColors.textMuted;
    final accentColor = isDark ? AppColors.primaryFixedDim : AppColors.primary;
    final initials = _initialsFor(auth.currentUser);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: null,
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
              child: const Icon(Icons.account_balance_wallet,
                  color: Colors.white, size: 18),
            ),
            const SizedBox(width: 8),
            Text(
              'Goals & Insights',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDark ? AppColors.darkTextPrimary : AppColors.primary,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: CircleAvatar(
              radius: 16,
              backgroundColor: AppColors.primary,
              child: Text(
                initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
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
                  border: Border.all(color: cardBorder),
                ),
                child: Row(
                  children: [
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
                              Icons.savings_rounded,
                              size: 16,
                              color: isDark ? Colors.white : AppColors.primary,
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'Budget & Goals',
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
                    Expanded(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () {
                          if (widget.onSwitchToInsights != null) {
                            widget.onSwitchToInsights!();
                          } else {
                            Navigator.of(context).pushReplacementNamed('/insights');
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.auto_awesome, size: 16, color: mutedColor),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  'Insights',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: mutedColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),

              if (_selectedTab == 0) ...[
                // 1. Live Current Month & Budget Status Pill
                SizedBox(
                  width: double.infinity,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius:
                              BorderRadius.circular(AppTheme.pillBorderRadius),
                          border: Border.all(color: cardBorder),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.calendar_month,
                                color: accentColor, size: 16),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                monthLabel,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                    color: titleColor),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: statusBadgeBg,
                          borderRadius:
                              BorderRadius.circular(AppTheme.pillBorderRadius),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(statusBadgeIcon,
                                color: statusBadgeColor, size: 13),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                statusBadgeText,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: statusBadgeColor),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
              ],

              // 2. Segment Switcher (Budgets vs Goals)
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF131C31)
                      : AppColors.surfaceContainerHigh,
                  borderRadius:
                      BorderRadius.circular(AppTheme.inputBorderRadius),
                  border: isDark
                      ? Border.all(color: const Color(0xFF1E293B))
                      : null,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedTab = 0),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(
                              vertical: 8, horizontal: 6),
                          decoration: BoxDecoration(
                            color: _selectedTab == 0
                                ? (isDark
                                    ? const Color(0xFF1E3A8A)
                                    : AppColors.surfaceContainerLowest)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: _selectedTab == 0
                                ? [
                                    BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.08),
                                        blurRadius: 4)
                                  ]
                                : null,
                          ),
                          child: Text(
                            'Monthly Budget',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: _selectedTab == 0
                                  ? (isDark ? Colors.white : AppColors.primary)
                                  : (isDark
                                      ? const Color(0xFF94A3B8)
                                      : AppColors.textMuted),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedTab = 1),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(
                              vertical: 8, horizontal: 6),
                          decoration: BoxDecoration(
                            color: _selectedTab == 1
                                ? (isDark
                                    ? const Color(0xFF1E3A8A)
                                    : AppColors.surfaceContainerLowest)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                            boxShadow: _selectedTab == 1
                                ? [
                                    BoxShadow(
                                        color: Colors.black
                                            .withValues(alpha: 0.08),
                                        blurRadius: 4)
                                  ]
                                : null,
                          ),
                          child: Text(
                            'Savings Goals',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: _selectedTab == 1
                                  ? (isDark ? Colors.white : AppColors.primary)
                                  : (isDark
                                      ? const Color(0xFF94A3B8)
                                      : AppColors.textMuted),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppTheme.sectionSpacing),

              if (_selectedTab == 0) ...[
                if (!_alertBannerDismissed && thresholdAlerts.isNotEmpty) ...[
                  BudgetThresholdBanner(
                    alerts: thresholdAlerts,
                    onDismiss: () => setState(() => _alertBannerDismissed = true),
                  ),
                  const SizedBox(height: 12),
                ],
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Alert threshold:',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isDark ? const Color(0xFF94A3B8) : AppColors.textMuted,
                      ),
                    ),
                    ..._thresholdOptions.map((pct) {
                      final selected = _warningThresholdPercent.round() == pct.round();
                      return ChoiceChip(
                        label: Text('${pct.round()}%', style: const TextStyle(fontSize: 10.5)),
                        selected: selected,
                        visualDensity: VisualDensity.compact,
                        onSelected: (_) => _setWarningThreshold(pct),
                      );
                    }),
                  ],
                ),
                const SizedBox(height: 12),
                // 3. Monthly Budget Hero Card
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppTheme.cardPadding),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        AppColors.primary,
                        AppColors.primaryContainer
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius:
                        BorderRadius.circular(AppTheme.cardBorderRadius),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primary.withValues(alpha: 0.25),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('OVERVIEW',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                        fontSize: 10,
                                        letterSpacing: 1,
                                        color: AppColors.primaryFixedDim,
                                        fontWeight: FontWeight.bold)),
                                Text('Monthly Spending',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white)),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            key: const Key('edit_monthly_budget_button'),
                            borderRadius:
                                BorderRadius.circular(AppTheme.pillBorderRadius),
                            onTap: () => _showEditBudgetDialog(
                              context,
                              currentBudget: monthlyLimit,
                              currencySymbol: currencySymbol,
                              auth: auth,
                              profileProvider: profileProvider,
                            ),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(
                                    AppTheme.pillBorderRadius),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.28),
                                ),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.edit_outlined,
                                      size: 12, color: Colors.white),
                                  SizedBox(width: 4),
                                  Text(
                                    'Edit',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(
                                  AppTheme.pillBorderRadius),
                            ),
                            child: Text('$usedPercent% Used',
                                style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 18),

                      // Gauge & Figures Row (Live Ledger Totals)
                      Row(
                        children: [
                          Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 84,
                                height: 84,
                                child: CircularProgressIndicator(
                                  value: usedFraction,
                                  strokeWidth: 8,
                                  backgroundColor:
                                      Colors.white.withValues(alpha: 0.15),
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    overBudget
                                        ? AppColors.alertCoral
                                        : AppColors.secondaryContainer,
                                  ),
                                ),
                              ),
                              Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text('$usedPercent%',
                                      style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white)),
                                  const Text('spent',
                                      style: TextStyle(
                                          fontSize: 9,
                                          color: AppColors.primaryFixedDim)),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(width: 20),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Total Spent / Target',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                        fontSize: 11,
                                        color: AppColors.primaryFixedDim)),
                                const SizedBox(height: 2),
                                Wrap(
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Text(
                                      '$currencySymbol ${moneyFmt.format(totalSpent)}',
                                      style: const TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white),
                                    ),
                                    InkWell(
                                      borderRadius: BorderRadius.circular(6),
                                      onTap: () => _showEditBudgetDialog(
                                        context,
                                        currentBudget: monthlyLimit,
                                        currencySymbol: currencySymbol,
                                        auth: auth,
                                        profileProvider: profileProvider,
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 2, vertical: 1),
                                        child: Text(
                                          ' / $currencySymbol ${moneyFmt.format(monthlyLimit)}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.primaryFixedDim,
                                            decoration:
                                                TextDecoration.underline,
                                            decorationColor:
                                                AppColors.primaryFixedDim,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: AppColors.growthMintSubtle
                                        .withValues(alpha: 0.2),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.savings,
                                          size: 12,
                                          color: AppColors.secondaryFixed),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          'RM ${moneyFmt.format(remaining)} remaining',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.secondaryFixed),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Daily Safe Limit Sub-Banner (Live Remaining / Days Left)
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(
                              AppTheme.inputBorderRadius),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  const Icon(Icons.verified_user,
                                      size: 16,
                                      color: AppColors.secondaryFixed),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        const Text('DAILY SAFE LIMIT',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                                fontSize: 9,
                                                color: AppColors.primaryFixedDim,
                                                letterSpacing: 0.5)),
                                        Text(
                                            'RM ${moneyFmt.format(dailySafe)} / day',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text('$daysLeft days left',
                                style: const TextStyle(
                                    fontSize: 11, color: Colors.white70)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
              ],

              // 4. Content Switcher (Live Category Spending vs Savings Goals)
              if (_selectedTab == 0) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Category Spending ($monthLabel)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: titleColor),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                if (sortedCategories.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                      border: Border.all(color: cardBorder),
                    ),
                    child: Text(
                      'No expenses recorded for $monthLabel yet. Add a transaction to track category spending.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: mutedColor),
                    ),
                  )
                else
                  ...sortedCategories.map((entry) {
                    final cat = CategoryItem.getById(entry.key);
                    final share = totalSpent > 0 ? (entry.value / totalSpent).clamp(0.0, 1.0) : 0.0;
                    final sharePct = (share * 100).round();
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: _buildCategoryBudgetCard(
                        title: cat.name,
                        subtitle: '$sharePct% of monthly expenses',
                        icon: cat.icon,
                        spent: 'RM ${moneyFmt.format(entry.value)}',
                        limit: 'of RM ${moneyFmt.format(monthlyLimit)} budget',
                        percent: (entry.value / monthlyLimit).clamp(0.0, 1.0),
                        color: cat.color,
                        isAlert: entry.value > monthlyLimit * 0.5,
                      ),
                    );
                  }),
              ] else ...[
                // ---- Live Savings Goals Tab ----------------------------
                Consumer<SavingsGoalProvider>(
                  builder: (context, provider, _) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Header row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Expanded(
                              child: Text(
                                'Savings Goals',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.onSurface),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.growthMintSubtle,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${provider.activeGoals.length} Active',
                                style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.secondary),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),

                        // Loading state
                        if (provider.isLoading) ...[
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.all(32),
                              child: CircularProgressIndicator(
                                  color: AppColors.primary),
                            ),
                          ),
                        ]

                        // Error state
                        else if (provider.errorMessage != null) ...[
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.alertCoralSubtle,
                              borderRadius: BorderRadius.circular(
                                  AppTheme.inputBorderRadius),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.error_outline,
                                    color: AppColors.alertCoral, size: 18),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    provider.errorMessage!,
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.alertCoral),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ]

                        // Empty state
                        else if (provider.goals.isEmpty) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(28),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF131C31)
                                  : AppColors.surfaceContainerLowest,
                              borderRadius: BorderRadius.circular(
                                  AppTheme.cardBorderRadius),
                              border: Border.all(
                                  color: isDark
                                      ? const Color(0xFF1E293B)
                                      : AppColors.borderNeutral),
                            ),
                            child: Column(
                              children: [
                                Icon(Icons.savings_rounded,
                                    size: 48,
                                    color: (isDark
                                            ? AppColors.primaryFixedDim
                                            : AppColors.primary)
                                        .withValues(alpha: 0.45)),
                                const SizedBox(height: 10),
                                Text(
                                  'No savings goals yet',
                                  style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: isDark
                                          ? const Color(0xFFF1F5F9)
                                          : AppColors.onSurface),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Start quickly with a template or tap "+ Add New Goal".',
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: isDark
                                          ? const Color(0xFF94A3B8)
                                          : AppColors.textMuted),
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 14),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  alignment: WrapAlignment.center,
                                  children: [
                                    ActionChip(
                                      label: const Text(
                                          '+ Emergency Fund (RM 5,000)',
                                          style: TextStyle(fontSize: 11.5)),
                                      onPressed: () => _showAddGoalDialog(
                                        context,
                                        provider,
                                        presetName: 'Emergency Fund',
                                        presetTarget: 5000,
                                      ),
                                    ),
                                    ActionChip(
                                      label: const Text(
                                          '+ Travel & Vacation (RM 2,000)',
                                          style: TextStyle(fontSize: 11.5)),
                                      onPressed: () => _showAddGoalDialog(
                                        context,
                                        provider,
                                        presetName: 'Travel & Vacation',
                                        presetTarget: 2000,
                                      ),
                                    ),
                                    ActionChip(
                                      label: const Text(
                                          '+ New Gadget (RM 3,000)',
                                          style: TextStyle(fontSize: 11.5)),
                                      onPressed: () => _showAddGoalDialog(
                                        context,
                                        provider,
                                        presetName: 'New Gadget',
                                        presetTarget: 3000,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ]

                        // Goal list
                        else ...[
                          ...provider.goals.map((goal) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: GoalCard(
                                  goal: goal,
                                  onDeposit: () => _showDepositDialog(
                                      context, goal, provider),
                                  onEdit: () => _showEditGoalDialog(
                                      context, goal, provider),
                                  onDelete: () => _showDeleteConfirmDialog(
                                      context, goal, provider),
                                ),
                              )),
                        ],

                        const SizedBox(height: 14),
                        // Add goal button
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: OutlinedButton.icon(
                            onPressed: () =>
                                _showAddGoalDialog(context, provider),
                            icon: const Icon(Icons.add_circle_outline,
                                color: AppColors.primary, size: 18),
                            label: const Text('+ Add New Goal',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary)),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(
                                  color: AppColors.borderNeutral),
                              backgroundColor:
                                  AppColors.surfaceContainerLowest,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                      AppTheme.inputBorderRadius)),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],

              const SizedBox(height: 20),

              // 5. Contextual Proactive Recommendation (Unified Light/Dark Theme)
              Container(
                padding: const EdgeInsets.all(AppTheme.cardPadding),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF064E3B).withValues(alpha: 0.35)
                      : AppColors.growthMintSubtle,
                  borderRadius:
                      BorderRadius.circular(AppTheme.cardBorderRadius),
                  border: isDark
                      ? Border.all(color: const Color(0xFF065F46))
                      : null,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF065F46) : Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.auto_awesome,
                        size: 16,
                        color: isDark ? AppColors.secondaryFixed : AppColors.secondary,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('FinWise Smart Tip',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? AppColors.secondaryFixed : AppColors.secondary)),
                          const SizedBox(height: 2),
                          Text(
                            totalSpent > 0
                                ? 'You have RM ${moneyFmt.format(remaining)} remaining in your $monthLabel budget (RM ${moneyFmt.format(dailySafe)}/day for the next $daysLeft days).'
                                : 'Log your transactions in $monthLabel to get live daily safe spending limits and category alerts.',
                            style: TextStyle(
                                fontSize: 12,
                                color: titleColor,
                                height: 1.3),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 112), // Generous bottom scroll clearance above bottom nav
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryBudgetCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required String spent,
    required String limit,
    required double percent,
    required Color color,
    bool isAlert = false,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkCard : AppColors.surfaceContainerLowest;
    final cardBorder = isAlert
        ? AppColors.alertCoral
        : (isDark ? AppColors.darkBorder : AppColors.borderNeutral);
    final titleColor = isDark ? AppColors.darkTextPrimary : AppColors.onSurface;
    final mutedColor = isDark ? AppColors.darkTextMuted : AppColors.textMuted;

    return Container(
      padding: const EdgeInsets.all(AppTheme.cardPadding),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
        border: Border.all(color: cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.16 : 0.02),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: isDark ? 0.2 : 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, color: color, size: 18),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: titleColor)),
                          Text(subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                  fontSize: 11, color: mutedColor)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: isAlert
                      ? AppColors.alertCoralSubtle
                      : color.withValues(alpha: isDark ? 0.2 : 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${(percent * 100).toInt()}% Used',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isAlert ? AppColors.alertCoral : color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(spent,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: isAlert ? AppColors.alertCoral : titleColor)),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(limit,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11, color: mutedColor)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 6,
              backgroundColor: isDark ? AppColors.darkSurfaceHigh : AppColors.surfaceContainerHigh,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }

  // =========================================================================
  // CRUD Dialog Helpers
  // =========================================================================

  void _showAddGoalDialog(
    BuildContext context,
    SavingsGoalProvider provider, {
    String? presetName,
    double? presetTarget,
  }) {
    _showGoalFormDialog(
      context: context,
      title: 'New Savings Goal',
      initialName: presetName,
      initialTarget: presetTarget,
      onSubmit: (name, targetAmount, targetDate, initialSaved) async {
        final error = await provider.addGoal(
          goalName: name,
          targetAmount: targetAmount,
          targetDate: targetDate,
          currentSavedAmount: initialSaved,
        );
        return error;
      },
    );
  }

  void _showEditGoalDialog(
      BuildContext context, SavingsGoal goal, SavingsGoalProvider provider) {
    _showGoalFormDialog(
      context: context,
      title: 'Edit Goal',
      initialName: goal.goalName,
      initialTarget: goal.targetAmount,
      initialDate: goal.targetDate,
      showInitialSaved: false,
      onSubmit: (name, targetAmount, targetDate, _) async {
        final error = await provider.updateGoal(
          goalId: goal.id,
          goalName: name,
          targetAmount: targetAmount,
          targetDate: targetDate,
        );
        return error;
      },
    );
  }

  /// Generic reusable form dialog for Add / Edit.
  void _showGoalFormDialog({
    required BuildContext context,
    required String title,
    required Future<String?> Function(String, double, DateTime, double)
        onSubmit,
    String? initialName,
    double? initialTarget,
    DateTime? initialDate,
    bool showInitialSaved = true,
  }) {
    final nameCtrl = TextEditingController(text: initialName ?? '');
    final targetCtrl = TextEditingController(
        text: initialTarget != null ? initialTarget.toStringAsFixed(2) : '');
    final savedCtrl = TextEditingController(text: '0.00');
    DateTime selectedDate =
        initialDate ?? DateTime.now().add(const Duration(days: 30));
    String? errorMsg;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return AlertDialog(
            title: Text(title,
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.onSurface)),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (errorMsg != null) ...[
                    Container(
                      padding: const EdgeInsets.all(10),
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                          color: AppColors.alertCoralSubtle,
                          borderRadius: BorderRadius.circular(8)),
                      child: Text(errorMsg!,
                          style: const TextStyle(
                              fontSize: 12, color: AppColors.alertCoral)),
                    ),
                  ],
                  _DialogField(
                      controller: nameCtrl,
                      label: 'Goal Name',
                      hint: 'e.g. Emergency Fund'),
                  const SizedBox(height: 12),
                  _DialogField(
                      controller: targetCtrl,
                      label: 'Target Amount (RM)',
                      hint: '5000.00',
                      keyboardType:
                          TextInputType.numberWithOptions(decimal: true)),
                  const SizedBox(height: 12),
                  if (showInitialSaved) ...[
                    _DialogField(
                        controller: savedCtrl,
                        label: 'Already Saved (RM)',
                        hint: '0.00',
                        keyboardType:
                            TextInputType.numberWithOptions(decimal: true)),
                    const SizedBox(height: 12),
                  ],
                  const Text('Target Date',
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurface)),
                  const SizedBox(height: 6),
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: ctx,
                        initialDate: selectedDate,
                        firstDate: DateTime.now(),
                        lastDate:
                            DateTime.now().add(const Duration(days: 365 * 10)),
                      );
                      if (picked != null) {
                        setDialogState(() => selectedDate = picked);
                      }
                    },
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        border: Border.all(color: AppColors.borderNeutral),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_month,
                              size: 16, color: AppColors.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              DateFormat('d MMM yyyy').format(selectedDate),
                              style: const TextStyle(
                                  fontSize: 13, color: AppColors.onSurface),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel',
                    style: TextStyle(color: AppColors.textMuted)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white),
                onPressed: () async {
                  final name = nameCtrl.text.trim();
                  final targetAmount =
                      double.tryParse(targetCtrl.text.replaceAll(',', '')) ??
                          -1;
                  final savedAmount =
                      double.tryParse(savedCtrl.text.replaceAll(',', '')) ??
                          0.0;

                  final err = await onSubmit(
                      name, targetAmount, selectedDate, savedAmount);
                  if (err == null) {
                    if (ctx.mounted) Navigator.pop(ctx);
                  } else {
                    setDialogState(() => errorMsg = err);
                  }
                },
                child: const Text('Save'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showDepositDialog(
      BuildContext context, SavingsGoal goal, SavingsGoalProvider provider) {
    final amountCtrl = TextEditingController();
    String? errorMsg;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) {
          return AlertDialog(
            title: Text('Add Deposit',
                style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.onSurface)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Goal: ${goal.goalName}',
                    style: const TextStyle(
                        fontSize: 12, color: AppColors.textMuted)),
                const SizedBox(height: 12),
                if (errorMsg != null) ...[
                  Container(
                    padding: const EdgeInsets.all(10),
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                        color: AppColors.alertCoralSubtle,
                        borderRadius: BorderRadius.circular(8)),
                    child: Text(errorMsg!,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.alertCoral)),
                  ),
                ],
                _DialogField(
                  controller: amountCtrl,
                  label: 'Deposit Amount (RM)',
                  hint: '100.00',
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Cancel',
                    style: TextStyle(color: AppColors.textMuted)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.secondary,
                    foregroundColor: Colors.white),
                onPressed: () async {
                  final amount =
                      double.tryParse(amountCtrl.text.replaceAll(',', '')) ??
                          -1;
                  final err = await provider.depositToGoal(
                      goalId: goal.id, depositAmount: amount);
                  if (err == null) {
                    if (ctx.mounted) Navigator.pop(ctx);
                  } else {
                    setDialogState(() => errorMsg = err);
                  }
                },
                child: const Text('Add'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showDeleteConfirmDialog(
      BuildContext context, SavingsGoal goal, SavingsGoalProvider provider) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Goal',
            style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.alertCoral)),
        content: Text(
            'Are you sure you want to delete "${goal.goalName}"? This cannot be undone.',
            style: const TextStyle(fontSize: 13)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel',
                style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.alertCoral,
                foregroundColor: Colors.white),
            onPressed: () async {
              Navigator.pop(ctx);
              await provider.deleteGoal(goal.id);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// Private dialog text field helper
// ============================================================
class _DialogField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final TextInputType keyboardType;

  const _DialogField({
    required this.controller,
    required this.label,
    required this.hint,
    this.keyboardType = TextInputType.text,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.onSurface)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          style: const TextStyle(fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle:
                const TextStyle(color: AppColors.textMuted, fontSize: 13),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.borderNeutral)),
            enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.borderNeutral)),
            focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide:
                    const BorderSide(color: AppColors.primary, width: 1.5)),
          ),
        ),
      ],
    );
  }
}

class _EditMonthlyBudgetDialog extends StatefulWidget {
  final double currentBudget;
  final String currencySymbol;
  final bool isDemo;

  const _EditMonthlyBudgetDialog({
    required this.currentBudget,
    required this.currencySymbol,
    required this.isDemo,
  });

  @override
  State<_EditMonthlyBudgetDialog> createState() =>
      _EditMonthlyBudgetDialogState();
}

class _EditMonthlyBudgetDialogState extends State<_EditMonthlyBudgetDialog> {
  static const List<double> _presets = [1500, 2500, 3500, 5000];
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        TextEditingController(text: widget.currentBudget.toStringAsFixed(2));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).brightness == Brightness.dark
        ? AppColors.darkTextMuted
        : AppColors.textMuted;

    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: const Row(
        children: [
          Icon(Icons.tune_rounded, color: AppColors.primary, size: 20),
          SizedBox(width: 8),
          Text(
            'Edit Monthly Budget',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ],
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _controller,
                autofocus: true,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: 'Monthly Limit (${widget.currencySymbol})',
                  prefixText: '${widget.currencySymbol} ',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                validator: (raw) {
                  final parsed = double.tryParse(
                    (raw ?? '').replaceAll(',', '').trim(),
                  );
                  if (parsed == null || !parsed.isFinite || parsed <= 0) {
                    return 'Enter an amount greater than 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _presets.map((amount) {
                  return ActionChip(
                    label: Text(
                      '${widget.currencySymbol} ${amount.toStringAsFixed(0)}',
                      style: const TextStyle(fontSize: 11.5),
                    ),
                    visualDensity: VisualDensity.compact,
                    onPressed: () {
                      _controller.text = amount.toStringAsFixed(2);
                      _controller.selection = TextSelection.fromPosition(
                        TextPosition(offset: _controller.text.length),
                      );
                    },
                  );
                }).toList(),
              ),
              const SizedBox(height: 10),
              Text(
                widget.isDemo
                    ? 'Demo mode: changes are saved locally on this device and synced across Budget, AI Chat, AI Summary & Alerts.'
                    : 'Synced across Budget, Profile, AI Chat, AI Summary & Alerts.',
                style: TextStyle(fontSize: 11, color: muted),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState?.validate() != true) return;
            final parsed =
                double.parse(_controller.text.replaceAll(',', '').trim());
            Navigator.of(context).pop(parsed);
          },
          style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
          child: const Text('Save'),
        ),
      ],
    );
  }
}

// AIO-41: Monthly budget and savings goals UI.
// AIO-108: Budget tracking UI.
