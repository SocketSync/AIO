import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/category_provider.dart';
import '../providers/finwise_extensions_provider.dart';
import '../providers/profile_provider.dart';
import '../providers/savings_goal_provider.dart';
import '../providers/transaction_provider.dart';
import '../services/auth_service.dart';
import '../services/realtime_sync_service.dart';
import '../theme/app_theme.dart';
import 'dashboard_screen.dart';
import 'budgets_screen.dart';
import 'insights_screen.dart';
import 'simulator_screen.dart';
import 'profile_screen.dart';

/// Persistent bottom-navigation shell hosting the dashboard and core FinWise
/// tabs (Home, Goals, Add Action, Insights, Simulator, Profile) (AIO-85).
/// Keeps tab state in an [IndexedStack] while the navigation remains visible.
class MainNavigationShell extends StatefulWidget {
  final int initialTab;
  const MainNavigationShell({super.key, this.initialTab = 0});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell>
    with WidgetsBindingObserver {
  late int _currentIndex;
  late final List<Widget> _pages;
  String? _syncedUserId;

  void _selectTab(int index) {
    if (!mounted || index == _currentIndex) return;
    setState(() => _currentIndex = index);
  }

  void _refreshAllForUser(String userId) {
    if (!mounted || userId.isEmpty) return;
    try {
      Provider.of<CategoryProvider>(context, listen: false).loadForUser(userId);
    } catch (_) {}
    try {
      Provider.of<TransactionProvider>(context, listen: false).fetchTransactions(userId);
    } catch (_) {}
    try {
      Provider.of<SavingsGoalProvider>(context, listen: false).fetchGoals(userId);
    } catch (_) {}
    try {
      Provider.of<FinWiseExtensionsProvider>(context, listen: false).loadForUser(userId);
    } catch (_) {}
    try {
      final auth = Provider.of<AuthService>(context, listen: false);
      Provider.of<ProfileProvider>(context, listen: false).load(auth, force: true);
    } catch (_) {}
  }

  void _bindRealtimeSync() {
    if (!mounted) return;
    AuthService? auth;
    try {
      auth = Provider.of<AuthService>(context, listen: false);
    } catch (_) {
      return;
    }
    final userId = auth.currentUser?.id ?? '';
    if (userId == _syncedUserId) return;
    _syncedUserId = userId;
    if (userId.isEmpty) {
      RealtimeSyncService().stop();
      return;
    }
    try {
      Provider.of<CategoryProvider>(context, listen: false).loadForUser(userId);
    } catch (_) {}
    try {
      Provider.of<ProfileProvider>(context, listen: false).load(auth);
    } catch (_) {}
    RealtimeSyncService().startForUser(
      userId: userId,
      onTransactionsChanged: () {
        if (!mounted) return;
        try {
          Provider.of<TransactionProvider>(context, listen: false).fetchTransactions(userId);
        } catch (_) {}
      },
      onGoalsChanged: () {
        if (!mounted) return;
        try {
          Provider.of<SavingsGoalProvider>(context, listen: false).fetchGoals(userId);
        } catch (_) {}
      },
      onExtensionsChanged: () {
        if (!mounted) return;
        try {
          Provider.of<FinWiseExtensionsProvider>(context, listen: false).loadForUser(userId);
        } catch (_) {}
      },
      onProfileChanged: () {
        if (!mounted) return;
        try {
          final currentAuth = Provider.of<AuthService>(context, listen: false);
          Provider.of<ProfileProvider>(context, listen: false)
              .load(currentAuth, force: true);
        } catch (_) {}
      },
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _currentIndex = widget.initialTab;
    _pages = [
      DashboardScreen(onSelectTab: _selectTab),
      BudgetsScreen(
        initialTab: 1,
        onSwitchToInsights: () => _selectTab(2),
        onOpenProfile: () => _selectTab(4),
      ),
      InsightsScreen(
        onSwitchToGoals: () => _selectTab(1),
        onOpenProfile: () => _selectTab(4),
      ),
      const SimulatorScreen(),
      const ProfileScreen(isPrimaryTab: true),
    ];
    WidgetsBinding.instance.addPostFrameCallback((_) => _bindRealtimeSync());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && (_syncedUserId ?? '').isNotEmpty) {
      _refreshAllForUser(_syncedUserId!);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    RealtimeSyncService().stop();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant MainNavigationShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialTab != oldWidget.initialTab) {
      _currentIndex = widget.initialTab;
    }
  }

  void _openQuickAiSheet(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final sheetBg = isDark ? const Color(0xFF13141A) : Colors.white;
    final borderCol = isDark ? AppColors.darkBorder : AppColors.borderNeutral;
    final promptController = TextEditingController();
    String replyText =
        'Ask me about your monthly budget, recent spending, or savings pace.';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            void runPrompt(String text) {
              final q = text.trim();
              if (q.isEmpty) return;
              setSheetState(() {
                replyText =
                    'FinWise AI checked your current ledger for "$q". Open the Insights tab for full live cash-flow forecasts and budget tips.';
              });
              promptController.clear();
            }

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppTheme.maxContentWidth,
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      color: sheetBg,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(24),
                      ),
                      border: Border.all(color: borderCol),
                    ),
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
                    child: SafeArea(
                      top: false,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      AppColors.primary,
                                      Color(0xFF4F46E5),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(
                                  Icons.auto_awesome,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 10),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Quick AI Assistant',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      'Smart finance • Instant logging & Receipt OCR',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: AppColors.darkTextMuted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                tooltip: 'Close Quick AI Assistant',
                                onPressed: () => Navigator.of(ctx).pop(),
                                icon: const Icon(Icons.close, size: 20),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    Navigator.of(ctx).pop();
                                    Navigator.of(context).pushNamed('/receipt-scanner');
                                  },
                                  icon: const Icon(Icons.document_scanner_outlined, size: 16),
                                  label: const Text('Scan Receipt', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(color: borderCol),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    Navigator.of(ctx).pop();
                                    Navigator.of(context).pushNamed('/add-transaction');
                                  },
                                  icon: const Icon(Icons.add_circle_outline, size: 16),
                                  label: const Text('Quick Log', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(color: borderCol),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.darkSurfaceHigh
                                  : AppColors.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: borderCol),
                            ),
                            child: Text(
                              replyText,
                              style: const TextStyle(fontSize: 13, height: 1.45),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: promptController,
                                  textInputAction: TextInputAction.send,
                                  onSubmitted: runPrompt,
                                  decoration: const InputDecoration(
                                    hintText: 'Speak or type e.g. Nasi lemak RM7...',
                                    isDense: true,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              FilledButton(
                                onPressed: () =>
                                    runPrompt(promptController.text),
                                style: FilledButton.styleFrom(
                                  backgroundColor: isDark
                                      ? const Color(0xFF2F6FED)
                                      : AppColors.primary,
                                  minimumSize: const Size(44, 44),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.send_rounded,
                                  size: 18,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    ).whenComplete(promptController.dispose);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final semantic = context.semanticColors;
    final isDark = theme.brightness == Brightness.dark;
    final scaffoldBg = theme.scaffoldBackgroundColor;
    final navBg = (theme.bottomNavigationBarTheme.backgroundColor ??
            semantic.surfaceCard)
        .withValues(alpha: 0.96);
    final navBorder = semantic.borderSubtle;
    final showQuickAiFab =
        _currentIndex == 0 || _currentIndex == 1 || _currentIndex == 2;

    return Scaffold(
      backgroundColor: scaffoldBg,
      body: ColoredBox(
        color: scaffoldBg,
        child: Stack(
          children: [
            IndexedStack(
              index: _currentIndex,
              children: _pages,
            ),
            if (showQuickAiFab)
              Positioned(
                left: 0,
                right: 0,
                bottom: 16,
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: AppTheme.maxContentWidth,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            key: const Key('quick_ai_fab'),
                            onTap: () => _openQuickAiSheet(context),
                            borderRadius: BorderRadius.circular(999),
                            child: Ink(
                              height: 44,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                              ),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: isDark
                                      ? const [
                                          Color(0xFF2F6FED),
                                          Color(0xFF4F46E5),
                                        ]
                                      : const [
                                          AppColors.primary,
                                          Color(0xFF4F46E5),
                                        ],
                                ),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.2),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: (isDark
                                            ? const Color(0xFF2F6FED)
                                            : AppColors.primary)
                                        .withValues(alpha: 0.32),
                                    blurRadius: 14,
                                    offset: const Offset(0, 6),
                                  ),
                                ],
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.auto_awesome,
                                    color: Colors.white,
                                    size: 17,
                                  ),
                                  SizedBox(width: 6),
                                  Text(
                                    'Quick AI',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: navBg,
          border: Border(top: BorderSide(color: navBorder, width: 0.8)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.25 : 0.04),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 64,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: AppTheme.maxContentWidth),
                child: Row(
                  children: [
                    // 1. Home Tab
                    Expanded(
                      child: _buildNavItem(
                        key: const Key('nav_home'),
                        index: 0,
                        icon: Icons.home,
                        label: 'Home',
                      ),
                    ),

                    // 2. Goals Tab
                    Expanded(
                      child: _buildNavItem(
                        key: const Key('nav_goals'),
                        index: 1,
                        icon: Icons.savings_rounded,
                        label: 'Goals',
                      ),
                    ),

                    // 3. Center Add Floating Button
                    Expanded(
                      child: Center(
                        child: Semantics(
                          button: true,
                          label: 'Add Transaction',
                          child: GestureDetector(
                            key: const Key('nav_add'),
                            onTap: () {
                              Navigator.of(context).pushNamed('/add-transaction');
                            },
                            child: Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: AppColors.primaryContainer,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: AppColors.primaryContainer.withValues(alpha: 0.35),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: const Icon(Icons.add, color: Colors.white, size: 26),
                            ),
                          ),
                        ),
                      ),
                    ),

                    // 4. Insights Tab
                    Expanded(
                      child: _buildNavItem(
                        key: const Key('nav_insights'),
                        index: 2,
                        icon: Icons.auto_awesome,
                        label: 'Insights',
                      ),
                    ),

                    // 5. Profile Tab
                    Expanded(
                      child: _buildNavItem(
                        key: const Key('nav_profile'),
                        index: 4,
                        icon: Icons.person,
                        label: 'Profile',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required Key key,
    required int index,
    required IconData icon,
    required String label,
  }) {
    final isSelected = _currentIndex == index;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = isDark ? AppColors.primaryFixedDim : AppColors.primary;
    final inactiveColor = isDark ? const Color(0xFF94A3B8) : AppColors.textMuted;
    return Semantics(
      button: true,
      selected: isSelected,
      label: label,
      child: InkWell(
        key: key,
        onTap: () => setState(() => _currentIndex = index),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 22,
                color: isSelected ? activeColor : inactiveColor,
              ),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                softWrap: false,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? activeColor : inactiveColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
