import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/category_item.dart';
import '../models/transaction_record.dart';
import '../providers/profile_provider.dart';
import '../providers/savings_goal_provider.dart';
import '../providers/transaction_provider.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/add_edit_transaction_dialog.dart';
import '../widgets/monthly_category_breakdown_card.dart';
import '../widgets/responsive_page_container.dart';
import '../widgets/transaction_card.dart';

/// Primary FinWise dashboard layout presenting the header, balance summaries,
/// quick actions, savings goals, AI receipt insights, and filterable
/// transaction cards (AIO-34, AIO-85).
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final TextEditingController _searchController = TextEditingController();
  final currencyFormat = NumberFormat.currency(symbol: 'RM ', decimalDigits: 2);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final auth = Provider.of<AuthService>(context, listen: false);
      Provider.of<ProfileProvider>(context, listen: false).load(auth);
      final userId = auth.currentUser?.id;
      if (userId == null || userId.isEmpty) return;
      Provider.of<TransactionProvider>(context, listen: false)
          .fetchTransactions(userId);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openEditTransactionDialog(TransactionRecord transaction) {
    showDialog(
      context: context,
      builder: (_) => AddEditTransactionDialog(
        transactionToEdit: transaction,
        onSave: ({
          required String title,
          required double amount,
          required TransactionType type,
          required String categoryId,
          String? accountType,
          String? accountName,
          required DateTime date,
          String? notes,
          List<Map<String, dynamic>> receiptItems = const [],
        }) async {
          final provider =
              Provider.of<TransactionProvider>(context, listen: false);
          final updated = transaction.copyWith(
            title: title,
            amount: amount,
            type: type,
            categoryId: categoryId,
            accountType: accountType,
            accountName: accountName,
            date: date,
            notes: notes,
            clearNotes: notes == null,
            clearAccount: accountType == null && accountName == null,
            receiptItems: receiptItems,
          );
          final success = await provider.updateTransaction(updated);
          if (mounted) {
            if (success) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Transaction "$title" updated!'),
                  backgroundColor: AppColors.primary,
                  duration: const Duration(seconds: 2),
                ),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                      provider.errorMessage ?? 'Failed to update transaction.'),
                  backgroundColor: AppColors.error,
                ),
              );
            }
          }
          return success;
        },
      ),
    );
  }

  void _confirmDeleteTransaction(TransactionRecord transaction) {
    final currency = context.read<ProfileProvider>().currency;
    final currencyFormat =
        NumberFormat.currency(symbol: '$currency ', decimalDigits: 2);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Transaction?'),
        content: Text(
            'Are you sure you want to remove "${transaction.title}" of ${currencyFormat.format(transaction.amount)}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel',
                style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              final provider =
                  Provider.of<TransactionProvider>(context, listen: false);
              final success = await provider.deleteTransaction(transaction.id);
              if (mounted && success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Transaction deleted from database.'),
                    backgroundColor: AppColors.error,
                    duration: Duration(seconds: 2),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showModuleInfo(
      String title, String description, IconData icon, Color color) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      backgroundColor: AppColors.surface,
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: color, size: 26),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.onSurface),
                        ),
                        const Text(
                          'FinWise Core Module',
                          style: TextStyle(
                              fontSize: 12, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                description,
                style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.onSurfaceVariant,
                    height: 1.5),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('Dismiss',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _handleSignOut() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Sign Out'),
        content: const Text(
            'Do you wish to log out of your FinWise Google session?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel',
                style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child:
                const Text('Sign Out', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      Provider.of<TransactionProvider>(context, listen: false).clear();
      Provider.of<SavingsGoalProvider>(context, listen: false).clear();
      await Provider.of<AuthService>(context, listen: false).signOut();
      if (mounted) {
        Navigator.of(context)
            .pushNamedAndRemoveUntil('/login', (route) => false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    final user = auth.currentUser;
    final displayName = user?.displayName ?? 'Smart User';
    final email = user?.email ?? 'verified@gmail.com';

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        centerTitle: false,
        title: Row(
          children: [
            Semantics(
              button: true,
              label: 'Open profile for $displayName',
              excludeSemantics: true,
              child: GestureDetector(
                onTap: () => Navigator.of(context).pushNamed('/profile'),
                child: CircleAvatar(
                  radius: 18,
                  backgroundColor: AppColors.primary,
                  child: (user?.photoUrl != null && user!.photoUrl!.isNotEmpty)
                      ? (user.photoUrl!.startsWith('http')
                          ? ClipOval(
                              child: Image.network(
                                user.photoUrl!,
                                width: 36,
                                height: 36,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Text(
                                  displayName.isNotEmpty
                                      ? displayName[0].toUpperCase()
                                      : 'U',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            )
                          : Text(
                              user.photoUrl!,
                              style: const TextStyle(fontSize: 16),
                            ))
                      : Text(
                          displayName.isNotEmpty
                              ? displayName[0].toUpperCase()
                              : 'U',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Hello, $displayName',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.onSurface),
                  ),
                  Text(
                    email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 11, color: AppColors.textMuted),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: AppColors.growthMintSubtle,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Row(
              children: [
                Icon(Icons.cloud_done, size: 14, color: AppColors.secondary),
                SizedBox(width: 4),
                Text(
                  'Live Sync',
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.secondary),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.manage_accounts,
                color: AppColors.primary, size: 22),
            tooltip: 'Profile & Settings',
            onPressed: () => Navigator.of(context).pushNamed('/profile'),
          ),
          IconButton(
            icon: const Icon(Icons.logout, color: AppColors.outline, size: 20),
            tooltip: 'Sign Out',
            onPressed: _handleSignOut,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).pushNamed('/add-transaction'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 4,
        icon: const Icon(Icons.add),
        label: const Text('Add Transaction',
            style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Consumer<TransactionProvider>(
        builder: (context, provider, child) {
          final transactions = provider.filteredTransactions;
          final visibleTransactions = provider.paginatedTransactions;
          final totalBalance = provider.totalBalance;
          final totalIncome = provider.totalIncome;
          final totalExpense = provider.totalExpense;

          return NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification is ScrollUpdateNotification &&
                  provider.hasMoreTransactions &&
                  notification.metrics.pixels >=
                      notification.metrics.maxScrollExtent - 180) {
                provider.loadMoreTransactions();
              }
              return false;
            },
            child: RefreshIndicator(
              onRefresh: () async {
                if (user != null) {
                  await provider.fetchTransactions(user.id);
                }
              },
              color: AppColors.primary,
              child: ResponsivePageContainer(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Total Balance Summary Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppTheme.cardPadding),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.primary, AppColors.primaryContainer],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius:
                          BorderRadius.circular(AppTheme.cardBorderRadius),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.25),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                provider.selectedMonth == null
                                    ? 'Total Net Balance'
                                    : 'Net Balance (${DateFormat('MMM yyyy').format(provider.selectedMonth!)})',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                    fontSize: 13,
                                    color: AppColors.primaryFixedDim,
                                    fontWeight: FontWeight.w500),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(
                                    AppTheme.pillBorderRadius),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.shield_outlined,
                                      size: 12,
                                      color: AppColors.secondaryFixed),
                                  SizedBox(width: 4),
                                  Text(
                                    'Encrypted DB',
                                    style: TextStyle(
                                        fontSize: 10,
                                        color: AppColors.secondaryFixed,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            currencyFormat.format(totalBalance),
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: -0.5,
                            ),
                          ),
                        ),
                        const SizedBox(height: 18),

                        // Income & Expense Breakdown Pills
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(
                                      AppTheme.inputBorderRadius),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: AppColors.secondaryFixed
                                            .withValues(alpha: 0.2),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.arrow_downward,
                                          color: AppColors.secondaryFixed,
                                          size: 14),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Income',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                                fontSize: 11,
                                                color:
                                                    AppColors.primaryFixedDim),
                                          ),
                                          Text(
                                            currencyFormat.format(totalIncome),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(
                                      AppTheme.inputBorderRadius),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: AppColors.alertCoral
                                            .withValues(alpha: 0.25),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.arrow_upward,
                                          color: Color(0xFFFF8A80), size: 14),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Expenses',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                                fontSize: 11,
                                                color:
                                                    AppColors.primaryFixedDim),
                                          ),
                                          Text(
                                            currencyFormat.format(totalExpense),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.white),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  MonthlyCategoryBreakdownCard(
                    transactions: provider.transactions,
                    isLoading: provider.isLoading,
                    errorMessage: provider.errorMessage,
                    onRetry: user == null
                        ? null
                        : () => provider.fetchTransactions(user.id),
                  ),
                  const SizedBox(height: 20),

                  // 2. Quick Action Buttons Grid (Budgeting, Savings Goals, AI Insights, Forecast, Simulator)
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Quick Services',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.onSurface),
                        ),
                      ),
                      SizedBox(width: 8),
                      Text(
                        '5 Core Modules',
                        style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                            fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  LayoutBuilder(
                    builder: (context, constraints) {
                      final columns = constraints.maxWidth >= 768
                          ? 4
                          : constraints.maxWidth >= 480
                              ? 3
                              : 2;
                      return GridView(
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: 10,
                          mainAxisSpacing: 10,
                          mainAxisExtent: 126,
                        ),
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        children: [
                          _buildQuickActionButton(
                            title: 'Budgeting',
                            subtitle: 'Spending limits',
                            icon: Icons.tune,
                            iconColor: AppColors.secondary,
                            backgroundColor: AppColors.growthMintSubtle,
                            onTap: () => _showModuleInfo(
                              'Dynamic Budgeting',
                              'Track category spending limits and receive instant push notifications as you approach or cross category thresholds.',
                              Icons.tune,
                              AppColors.secondary,
                            ),
                          ),
                          _buildQuickActionButton(
                            title: 'Savings Goals',
                            subtitle: 'Track your targets',
                            icon: Icons.savings_rounded,
                            iconColor: AppColors.primary,
                            backgroundColor: AppColors.primaryFixedDim
                                .withValues(alpha: 0.3),
                            onTap: () =>
                                Navigator.of(context).pushNamed('/goals'),
                          ),
                          _buildQuickActionButton(
                            title: 'AI Insights',
                            subtitle: 'Smart advice',
                            icon: Icons.auto_awesome,
                            iconColor: AppColors.primary,
                            backgroundColor: AppColors.primaryFixedDim
                                .withValues(alpha: 0.3),
                            onTap: () =>
                                Navigator.of(context).pushNamed('/insights'),
                          ),
                          _buildQuickActionButton(
                            title: 'Forecast',
                            subtitle: 'Future cash flows',
                            icon: Icons.trending_up,
                            iconColor: const Color(0xFF673AB7),
                            backgroundColor: const Color(0xFFEDE7F6),
                            onTap: () =>
                                Navigator.of(context).pushNamed('/insights'),
                          ),
                          _buildQuickActionButton(
                            title: 'Simulator',
                            subtitle: 'What-if test',
                            icon: Icons.science_outlined,
                            iconColor: const Color(0xFFE65100),
                            backgroundColor: const Color(0xFFFFF3E0),
                            onTap: () => _showModuleInfo(
                              'Financial Simulator',
                              'Simulate hypothetical scenarios (e.g. buying a new laptop, rent increase, or salary raise) to visualize impact before deciding.',
                              Icons.science_outlined,
                              const Color(0xFFE65100),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 20),

                  // 3. Search & Filter Bar
                  Container(
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLowest,
                      borderRadius:
                          BorderRadius.circular(AppTheme.cardBorderRadius),
                      border: Border.all(color: AppColors.borderNeutral),
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (val) => provider.setSearchQuery(val),
                      style: const TextStyle(fontSize: 13),
                      decoration: InputDecoration(
                        labelText: 'Search transactions',
                        hintText: 'Search transactions by description...',
                        prefixIcon: const Icon(Icons.search,
                            size: 20, color: AppColors.textMuted),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                tooltip: 'Clear transaction search',
                                icon: const Icon(Icons.clear,
                                    size: 18, color: AppColors.textMuted),
                                onPressed: () {
                                  _searchController.clear();
                                  provider.setSearchQuery('');
                                },
                              )
                            : null,
                        border: InputBorder.none,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Month Filter Bar (AIO-100)
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Previous Month',
                        visualDensity: VisualDensity.compact,
                        onPressed: provider.previousMonth,
                        icon: const Icon(Icons.chevron_left,
                            size: 20, color: AppColors.primary),
                      ),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerLowest,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: provider.selectedMonth != null
                                  ? AppColors.primary.withValues(alpha: 0.45)
                                  : AppColors.borderNeutral,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.calendar_month,
                                  size: 15, color: AppColors.primary),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  provider.selectedMonth == null
                                      ? 'All Months'
                                      : DateFormat('MMMM yyyy')
                                          .format(provider.selectedMonth!),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.onSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Next Month',
                        visualDensity: VisualDensity.compact,
                        onPressed: provider.nextMonth,
                        icon: const Icon(Icons.chevron_right,
                            size: 20, color: AppColors.primary),
                      ),
                      if (provider.selectedMonth != null &&
                          MediaQuery.of(context).size.width > 480)
                        TextButton(
                          onPressed: () => provider.setMonthFilter(null),
                          child: const Text('All',
                              style: TextStyle(
                                  fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Category Filter Horizontal Scroll
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: const Text('All Categories'),
                            selected: provider.selectedCategory == null,
                            selectedColor: AppColors.primary,
                            labelStyle: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: provider.selectedCategory == null
                                  ? Colors.white
                                  : AppColors.onSurface,
                            ),
                            onSelected: (_) => provider.setCategoryFilter(null),
                          ),
                        ),
                        ...CategoryItem.defaultCategories.map((cat) {
                          final isSelected =
                              provider.selectedCategory == cat.id;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              avatar: Icon(cat.icon,
                                  size: 14,
                                  color: isSelected ? Colors.white : cat.color),
                              label: Text(cat.name),
                              selected: isSelected,
                              selectedColor: cat.color,
                              labelStyle: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: isSelected
                                    ? Colors.white
                                    : AppColors.onSurface,
                              ),
                              onSelected: (_) {
                                provider.setCategoryFilter(
                                    isSelected ? null : cat.id);
                              },
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 4. Section Header: Recent Transactions
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Flexible(
                              child: Text(
                                'Recent Transactions',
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
                                color: AppColors.surfaceContainerHigh,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${transactions.length}',
                                style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.primary),
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (provider.selectedCategory != null ||
                          provider.selectedMonth != null ||
                          provider.searchQuery.isNotEmpty)
                        TextButton(
                          onPressed: () {
                            _searchController.clear();
                            provider.clearFilters();
                          },
                          child: const Text('Clear Filter',
                              style: TextStyle(
                                  fontSize: 12, color: AppColors.primary)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // 5. Transaction Dynamic List or Empty State
                  if (provider.isLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child:
                            CircularProgressIndicator(color: AppColors.primary),
                      ),
                    )
                  else if (transactions.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                          vertical: 40, horizontal: 20),
                      margin: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLowest,
                        borderRadius:
                            BorderRadius.circular(AppTheme.cardBorderRadius),
                        border: Border.all(color: AppColors.borderNeutral),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: const BoxDecoration(
                              color: AppColors.surfaceContainerHigh,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.receipt_long_outlined,
                                size: 28, color: AppColors.textMuted),
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'No transactions recorded',
                            style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: AppColors.onSurface),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Tap "+ Add Transaction" to record your daily income or expenses.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                fontSize: 12, color: AppColors.textMuted),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () => Navigator.of(context)
                                .pushNamed('/add-transaction'),
                            icon: const Icon(Icons.add, size: 16),
                            label: const Text('Add Transaction'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        ],
                      ),
                    )
                  else ...[
                    ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: visibleTransactions.length,
                      itemBuilder: (context, index) {
                        final item = visibleTransactions[index];
                        return TransactionCard(
                          transaction: item,
                          onEdit: () => _openEditTransactionDialog(item),
                          onDelete: () => _confirmDeleteTransaction(item),
                        );
                      },
                    ),
                    if (transactions.length > provider.pageSize)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Column(
                          children: [
                            Text(
                              'Showing ${visibleTransactions.length} of ${transactions.length} transactions',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textMuted,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            if (provider.hasMoreTransactions) ...[
                              const SizedBox(height: 8),
                              SizedBox(
                                width: double.infinity,
                                child: OutlinedButton.icon(
                                  onPressed: provider.loadMoreTransactions,
                                  icon: const Icon(Icons.expand_more, size: 18),
                                  label: Text(
                                    'Load More (${provider.remainingTransactionCount} remaining)',
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: AppColors.primary,
                                    side: const BorderSide(
                                        color: AppColors.borderNeutral),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                  ],

                  const SizedBox(height: 80), // Space for FAB
                ],
              ),
            ),
            ),
          );
        },
      ),
    );
  }

  /// AIO-96: Builds an individual dashboard quick action button card.
  Widget _buildQuickActionButton({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color iconColor,
    required Color backgroundColor,
    required VoidCallback onTap,
  }) {
    return Semantics(
      button: true,
      label: '$title. $subtitle',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
            border: Border.all(color: AppColors.borderNeutral),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.02),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: iconColor, size: 18),
              ),
              const SizedBox(height: 8),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: AppColors.onSurface),
              ),
              const SizedBox(height: 2),
              Flexible(
                child: Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                      fontSize: 10, color: AppColors.textMuted, height: 1.2),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// AIO-105: Expandable transaction details card UI.
