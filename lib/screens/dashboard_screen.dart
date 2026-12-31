import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/category_item.dart';
import '../models/finwise_extensions_models.dart';
import '../models/transaction_record.dart';
import '../providers/finwise_extensions_provider.dart';
import '../providers/profile_provider.dart';
import '../providers/savings_goal_provider.dart';
import '../providers/theme_provider.dart';
import '../providers/transaction_provider.dart';
import '../services/app_update_service.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/add_edit_transaction_dialog.dart';
import '../widgets/ai_purchase_insight_card.dart';
import '../utils/demo_dataset_helper.dart';
import '../widgets/monthly_category_breakdown_card.dart';
import '../widgets/notifications_center_sheet.dart';
import '../widgets/responsive_page_container.dart';
import '../widgets/transaction_card.dart';
import 'add_transaction_screen.dart';
import 'split_bill_screen.dart';

/// Primary FinWise dashboard layout presenting the header, balance summaries,
/// quick actions, savings goals, AI receipt insights, and filterable
/// transaction cards (AIO-34, AIO-85).
class DashboardScreen extends StatefulWidget {
  final ValueChanged<int>? onSelectTab;
  const DashboardScreen({super.key, this.onSelectTab});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final TextEditingController _searchController = TextEditingController();
  final currencyFormat = NumberFormat.currency(symbol: 'RM ', decimalDigits: 2);
  bool _hideBalance = false;
  bool _excludeTripsInView = false;
  Set<String> _readNotificationIds = <String>{};
  AppUpdateFeed _appUpdateFeed = AppUpdateService.defaultFeed;

  Future<void> _loadReadNotifications() async {
    final ids = await NotificationsCenterHelper.loadReadIds();
    if (!mounted) return;
    setState(() => _readNotificationIds = ids);
  }

  Future<void> _loadAppUpdates() async {
    final cached = await AppUpdateService.loadCachedFeed();
    if (mounted) {
      setState(() => _appUpdateFeed = cached);
    }
    final latest = await AppUpdateService.fetchUpdates(forceRefresh: true);
    if (!mounted) return;
    setState(() => _appUpdateFeed = latest);
  }

  bool _isDemoAccount(AppUser? user) {
    final email = (user?.email ?? '').trim().toLowerCase();
    return email == 'demo@finwise-app.xyz' || (user?.id ?? '').startsWith('demo_');
  }

  void _resetDemoDataset(BuildContext context, AppUser? user) {
    final ext = _readExt();
    if (ext == null) return;
    final txProvider = Provider.of<TransactionProvider>(context, listen: false);
    final goalProvider = Provider.of<SavingsGoalProvider>(context, listen: false);
    final bundle = DemoDatasetHelper.resetDemoData(
      txProvider: txProvider,
      goalProvider: goalProvider,
      extProvider: ext,
      userId: (user?.id ?? '').isNotEmpty ? user!.id : 'demo_user',
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Demo reset: ${bundle.transactions.length} transactions, ${bundle.goals.length} goals, ${bundle.trips.length} trip & ${bundle.holdings.length} stocks ready!',
        ),
        backgroundColor: AppColors.secondary,
      ),
    );
  }

  FinWiseExtensionsProvider? _readExt() {
    try {
      return Provider.of<FinWiseExtensionsProvider>(context, listen: false);
    } catch (_) {
      return null;
    }
  }

  FinWiseExtensionsProvider? _watchExt() {
    try {
      return Provider.of<FinWiseExtensionsProvider>(context);
    } catch (_) {
      return null;
    }
  }

  @override
  void initState() {
    super.initState();
    _loadReadNotifications();
    _loadAppUpdates();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final auth = Provider.of<AuthService>(context, listen: false);
      final userId = auth.currentUser?.id;
      if (userId == null || userId.isEmpty) return;
      Provider.of<TransactionProvider>(context, listen: false)
          .fetchTransactions(userId);
      _readExt()?.loadForUser(userId);
    });
  }

  void _openCreateTripDialog({TripGroup? existing}) {
    final ext = _readExt();
    if (ext == null) return;
    final nameCtrl = TextEditingController(text: existing?.name ?? '');
    final budgetCtrl = TextEditingController(
      text: existing?.budget != null ? existing!.budget!.toStringAsFixed(2) : '',
    );
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? 'New Trip Group' : 'Edit Trip Group'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              autofocus: true,
              decoration: const InputDecoration(labelText: 'Trip Name', hintText: 'e.g. Japan27'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: budgetCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Target Budget (RM, optional)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final name = nameCtrl.text.trim();
              if (name.isEmpty) return;
              final b = double.tryParse(budgetCtrl.text.trim());
              if (existing == null) {
                ext.createTrip(name: name, budget: (b != null && b > 0) ? b : null);
              } else {
                ext.updateTrip(existing.id, name: name, budget: (b != null && b > 0) ? b : null, clearBudget: b == null || b <= 0);
              }
              Navigator.pop(ctx);
            },
            child: Text(existing == null ? 'Create' : 'Save'),
          ),
        ],
      ),
    );
  }

  void _openTripDetailSheet(TripGroup trip) {
    final ext = _readExt();
    if (ext == null) return;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        maxChildSize: 0.92,
        builder: (ctx, scrollCtrl) => Consumer2<TransactionProvider, FinWiseExtensionsProvider>(
          builder: (ctx, txProv, extProv, _) {
            final currentTrip = extProv.getTripById(trip.id);
            if (currentTrip == null) return const SizedBox.shrink();
            final stats = extProv.computeTripStats(currentTrip.id, txProv.transactions);
            return ListView(
              controller: scrollCtrl,
              padding: const EdgeInsets.all(20),
              children: [
                Row(
                  children: [
                    const Icon(Icons.flight_takeoff, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(currentTrip.name, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                          Text(stats.dateSpan, style: const TextStyle(fontSize: 11, color: AppColors.textMuted)),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () {
                        Navigator.pop(ctx);
                        _openCreateTripDialog(existing: currentTrip);
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: AppColors.error),
                      onPressed: () {
                        extProv.deleteTrip(currentTrip.id);
                        Navigator.pop(ctx);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [AppColors.primary, AppColors.primaryContainer]),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('All-Time Trip Total (${stats.count} expenses)', style: const TextStyle(fontSize: 11, color: Colors.white70)),
                      const SizedBox(height: 4),
                      Text(currencyFormat.format(stats.total), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: Colors.white)),
                      if (currentTrip.budget != null && currentTrip.budget! > 0) ...[
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: (stats.total / currentTrip.budget!).clamp(0, 1),
                          backgroundColor: Colors.white24,
                          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.secondaryFixed),
                        ),
                      ],
                    ],
                  ),
                ),
                if (stats.byMonth.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: stats.byMonth
                        .map((b) => Chip(label: Text('${b.label}: ${currencyFormat.format(b.total)}', style: const TextStyle(fontSize: 11))))
                        .toList(),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                        onPressed: () {
                          Navigator.pop(ctx);
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => AddTransactionScreen(initialTripId: currentTrip.id),
                            ),
                          );
                        },
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('Add Expense'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _openPullExistingSheet(currentTrip),
                        icon: const Icon(Icons.playlist_add, size: 16),
                        label: const Text('Pull Existing'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                ...stats.transactions.map((tx) {
                  final amt = extProv.effectiveExpenseAmount(tx);
                  return ListTile(
                    dense: true,
                    title: Text(tx.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
                    subtitle: Text(DateFormat('MMM d, yyyy').format(tx.date), style: const TextStyle(fontSize: 11)),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('-${currencyFormat.format(amt)}', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.alertCoral)),
                        IconButton(
                          icon: const Icon(Icons.link_off, size: 16),
                          onPressed: () => extProv.unlinkTxFromTrip(tx.id),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            );
          },
        ),
      ),
    );
  }

  void _openPullExistingSheet(TripGroup trip) {
    final ext = _readExt();
    final txProv = Provider.of<TransactionProvider>(context, listen: false);
    if (ext == null) return;
    final selected = txProv.transactions
        .where((tx) => tx.isExpense && ext.getTripIdForTx(tx.id) == trip.id)
        .map((tx) => tx.id)
        .toSet();
    final allExp = txProv.transactions.where((tx) => tx.isExpense).toList();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => SizedBox(
          height: MediaQuery.of(ctx).size.height * 0.7,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Pull into ${trip.name}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                    ElevatedButton(
                      onPressed: () {
                        ext.setTripTransactions(trip.id, txProv.transactions, selected);
                        Navigator.pop(ctx);
                      },
                      child: Text('Save (${selected.length})'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  children: allExp.map((tx) {
                    final checked = selected.contains(tx.id);
                    return CheckboxListTile(
                      value: checked,
                      title: Text(tx.title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                      subtitle: Text('${DateFormat('MMM d, yyyy').format(tx.date)} · ${currencyFormat.format(tx.amount)}'),
                      onChanged: (v) => setS(() {
                        if (v == true) {
                          selected.add(tx.id);
                        } else {
                          selected.remove(tx.id);
                        }
                      }),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openQuickPaybackSheet(TransactionRecord tx) {
    final ext = _readExt();
    if (ext == null) return;
    final ctrl = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Consumer<FinWiseExtensionsProvider>(
        builder: (ctx, extProv, _) {
          final summary = extProv.computeTxNetSummary(tx);
          final entries = summary.record?.entries ?? const [];
          return Padding(
            padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Update Payback · ${tx.title}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800)),
                const SizedBox(height: 10),
                Text('Paid ${currencyFormat.format(summary.paidAmount)} · Received ${currencyFormat.format(summary.receivedTotal)} · Net ${currencyFormat.format(summary.netAmount)}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.secondary)),
                if (entries.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    children: entries
                        .map((e) => Chip(
                              label: Text('+RM ${e.amount.toStringAsFixed(2)}${e.expr.isNotEmpty ? ' (${e.expr})' : ''}', style: const TextStyle(fontSize: 11)),
                              onDeleted: () => extProv.removePaybackEntry(tx.id, e.id),
                            ))
                        .toList(),
                  ),
                ],
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: ctrl,
                        autofocus: true,
                        decoration: const InputDecoration(labelText: 'Add received (supports calculation)', hintText: '0.00'),
                        onSubmitted: (_) {
                          final res = extProv.appendPaybacks(tx.id, ctrl.text);
                          if (res.ok) ctrl.clear();
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.secondary, foregroundColor: Colors.white),
                      onPressed: () {
                        final res = extProv.appendPaybacks(tx.id, ctrl.text);
                        if (res.ok) ctrl.clear();
                      },
                      child: const Text('Add'),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openQuickAssignTripSheet(TransactionRecord tx) {
    final ext = _readExt();
    if (ext == null) return;
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text('Add "${tx.title}" to Trip', style: const TextStyle(fontWeight: FontWeight.w800)),
            ),
            ...ext.trips.map((t) => ListTile(
                  leading: const Icon(Icons.flight_takeoff, color: AppColors.primary),
                  title: Text(t.name),
                  onTap: () {
                    ext.linkTxToTrip(tx.id, t.id);
                    Navigator.pop(ctx);
                  },
                )),
            ListTile(
              leading: const Icon(Icons.add_circle_outline, color: AppColors.primary),
              title: const Text('Create New Trip'),
              onTap: () {
                Navigator.pop(ctx);
                _openCreateTripDialog();
              },
            ),
          ],
        ),
      ),
    );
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
          final provider = Provider.of<TransactionProvider>(context, listen: false);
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
                  content: Text(provider.errorMessage ?? 'Failed to update transaction.'),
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
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Transaction?'),
        content: Text('Are you sure you want to remove "${transaction.title}" of ${currencyFormat.format(transaction.amount)}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(ctx).pop();
              final provider = Provider.of<TransactionProvider>(context, listen: false);
              final success = await provider.deleteTransaction(transaction.id);
              if (success) {
                final ext = _readExt();
                ext?.unlinkTxFromTrip(transaction.id);
                ext?.removeSplitRecord(transaction.id);
              }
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

  void _showModuleInfo(String title, String description, IconData icon, Color color) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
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
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.onSurface),
                        ),
                        const Text(
                          'FinWise Core Module',
                          style: TextStyle(fontSize: 12, color: AppColors.textMuted),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Text(
                description,
                style: const TextStyle(fontSize: 14, color: AppColors.onSurfaceVariant, height: 1.5),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                  child: const Text('Dismiss', style: TextStyle(fontWeight: FontWeight.bold)),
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
        content: const Text('Do you wish to log out of your FinWise Google session?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel', style: TextStyle(color: AppColors.textMuted)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('Sign Out', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      Provider.of<TransactionProvider>(context, listen: false).clear();
      Provider.of<SavingsGoalProvider>(context, listen: false).clear();
      await Provider.of<AuthService>(context, listen: false).signOut();
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
      }
    }
  }

  void _openCanIBuyRadar(
    BuildContext context, {
    required double totalBalance,
    required double totalIncome,
    required double totalExpense,
  }) {
    final itemController = TextEditingController();
    final priceController = TextEditingController();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? const Color(0xFF131C31) : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final price = double.tryParse(priceController.text.trim()) ?? 0.0;
            final afterBalance = totalBalance - price;
            final ratio = totalBalance > 0 ? (price / totalBalance) : (price > 0 ? 1.0 : 0.0);

            String verdictTitle = 'Enter an item price to check';
            String verdictSub = 'FinWise evaluates impact on your RM ${totalBalance.toStringAsFixed(2)} balance.';
            Color verdictColor = isDark ? const Color(0xFF94A3B8) : AppColors.textMuted;
            Color verdictBg = isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9);
            IconData verdictIcon = Icons.radar_rounded;

            if (price > 0) {
              if (afterBalance < 0 || ratio > 0.5) {
                verdictTitle = 'Exceeds Safe Spend Limit';
                verdictSub =
                    'After this purchase, your balance drops to ${currencyFormat.format(afterBalance)} (${(ratio * 100).toStringAsFixed(0)}% of available funds). Consider waiting or splitting the cost.';
                verdictColor = isDark ? const Color(0xFFFB7185) : const Color(0xFFDC2626);
                verdictBg = isDark
                    ? const Color(0xFF4C0519).withValues(alpha: 0.45)
                    : const Color(0xFFFEF2F2);
                verdictIcon = Icons.warning_amber_rounded;
              } else if (ratio > 0.2) {
                verdictTitle = 'Proceed with Caution';
                verdictSub =
                    'Uses ${(ratio * 100).toStringAsFixed(0)}% of your available balance, leaving ${currencyFormat.format(afterBalance)}. Make sure upcoming bills are covered.';
                verdictColor = isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706);
                verdictBg = isDark
                    ? const Color(0xFF451A03).withValues(alpha: 0.45)
                    : const Color(0xFFFFFBEB);
                verdictIcon = Icons.info_outline_rounded;
              } else {
                verdictTitle = 'Safe to Buy!';
                verdictSub =
                    'Only ${(ratio * 100).toStringAsFixed(1)}% of your balance. You will still have ${currencyFormat.format(afterBalance)} remaining.';
                verdictColor = isDark ? const Color(0xFF34D399) : const Color(0xFF059669);
                verdictBg = isDark
                    ? const Color(0xFF064E3B).withValues(alpha: 0.45)
                    : const Color(0xFFECFDF5);
                verdictIcon = Icons.check_circle_outline_rounded;
              }
            }

            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                20,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: isDark ? 0.3 : 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.radar_rounded,
                          color: isDark ? AppColors.primaryFixedDim : AppColors.primary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Can I Buy This?',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                            ),
                            Text(
                              'Instant Pre-Spend Decision Radar',
                              style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(ctx),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: itemController,
                    decoration: const InputDecoration(
                      labelText: 'What are you thinking of buying?',
                      hintText: 'e.g. AirPods, Dinner, Running Shoes',
                    ),
                    onChanged: (_) => setModalState(() {}),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: priceController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Estimated Price (RM)',
                      prefixText: 'RM ',
                    ),
                    onChanged: (_) => setModalState(() {}),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: verdictBg,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: verdictColor.withValues(alpha: 0.35)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(verdictIcon, color: verdictColor, size: 22),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                verdictTitle,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w800,
                                  color: verdictColor,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                verdictSub,
                                style: TextStyle(
                                  fontSize: 12,
                                  height: 1.4,
                                  color: isDark
                                      ? const Color(0xFFE2E8F0)
                                      : AppColors.onSurface,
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
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDark(context);
    final user = auth.currentUser;
    final displayName = user?.displayName ?? 'Smart User';
    final email = user?.email ?? 'verified@gmail.com';

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        title: Row(
          children: [
            GestureDetector(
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
                                displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                              ),
                            ),
                          )
                        : Text(user.photoUrl!, style: const TextStyle(fontSize: 16)))
                    : Text(
                        displayName.isNotEmpty ? displayName[0].toUpperCase() : 'U',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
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
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: isDark ? const Color(0xFFF1F5F9) : AppColors.onSurface,
                    ),
                  ),
                  Text(
                    email,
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
          ],
        ),
        actions: [
          // Notifications Center Bell
          Builder(
            builder: (bellCtx) {
              final txList = Provider.of<TransactionProvider>(bellCtx).transactions;
              final goalList = Provider.of<SavingsGoalProvider>(bellCtx).goals;
              final extProv = _watchExt();
              double budgetVal = 2500.0;
              try {
                final b = Provider.of<ProfileProvider>(bellCtx).monthlyBudget;
                if (b > 0) budgetVal = b;
              } catch (_) {}
              final alerts = NotificationsCenterHelper.computeNotifications(
                transactions: txList,
                goals: goalList,
                ext: extProv,
                monthlyBudget: budgetVal,
                updateFeed: _appUpdateFeed,
              );
              final unreadCount = alerts.where((a) => !_readNotificationIds.contains(a.id)).length;
              return IconButton(
                tooltip: 'Notifications',
                onPressed: () => showNotificationsCenterSheet(
                  bellCtx,
                  items: alerts,
                  readIds: _readNotificationIds,
                  onMarkedRead: _loadReadNotifications,
                  updateFeed: _appUpdateFeed,
                ),
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Icon(
                      Icons.notifications_outlined,
                      color: isDark ? AppColors.primaryFixedDim : AppColors.primary,
                      size: 22,
                    ),
                    if (unreadCount > 0)
                      Positioned(
                        right: -2,
                        top: -2,
                        child: Container(
                          width: 9,
                          height: 9,
                          decoration: const BoxDecoration(
                            color: AppColors.alertCoral,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          // One-Tap Soft Light / Dark Theme Toggle
          IconButton(
            tooltip: isDark ? 'Switch to Soft Light Mode' : 'Switch to Soft Dark Mode',
            onPressed: () => themeProvider.toggleTheme(context),
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              transitionBuilder: (child, anim) => RotationTransition(
                turns: Tween<double>(begin: 0.75, end: 1.0).animate(anim),
                child: ScaleTransition(scale: anim, child: child),
              ),
              child: Icon(
                isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                key: ValueKey(isDark),
                color: isDark ? const Color(0xFFFBBF24) : AppColors.primary,
                size: 21,
              ),
            ),
          ),
          IconButton(
            icon: Icon(
              Icons.manage_accounts,
              color: isDark ? AppColors.primaryFixedDim : AppColors.primary,
              size: 22,
            ),
            tooltip: 'Profile & Settings',
            onPressed: () => Navigator.of(context).pushNamed('/profile'),
          ),
          IconButton(
            icon: Icon(
              Icons.logout,
              color: isDark ? const Color(0xFF94A3B8) : AppColors.outline,
              size: 20,
            ),
            tooltip: 'Sign Out',
            onPressed: _handleSignOut,
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Consumer<TransactionProvider>(
          builder: (context, provider, child) {
            final ext = _watchExt();
            final rawTransactions = provider.filteredTransactions;
            final transactions = (ext != null && _excludeTripsInView)
                ? rawTransactions.where((t) => !t.isExpense || ext.getTripIdForTx(t.id) == null).toList()
                : rawTransactions;
            final cardBg = isDark ? AppColors.darkCard : AppColors.surfaceContainerLowest;
            final cardBorder = isDark ? AppColors.darkBorder : AppColors.borderNeutral;
            final titleColor = isDark ? AppColors.darkTextPrimary : AppColors.onSurface;
            final mutedColor = isDark ? AppColors.darkTextMuted : AppColors.textMuted;
            final accentColor = isDark ? AppColors.primaryFixedDim : AppColors.primary;
          final liquidRaw = rawTransactions.where((t) => t.isLiquidLedgerTransaction).toList();
          final totalIncome = provider.totalIncome;
          final totalExpense = ext != null
              ? liquidRaw
                  .where((t) => t.isExpense)
                  .fold<double>(0, (s, t) => s + ext.effectiveExpenseAmount(t))
              : provider.totalExpense;
          final totalBalance = totalIncome - totalExpense;
          final tripExpenseInView = ext != null
              ? liquidRaw
                  .where((t) => t.isExpense && ext.getTripIdForTx(t.id) != null)
                  .fold<double>(0, (s, t) => s + ext.effectiveExpenseAmount(t))
              : 0.0;

          return RefreshIndicator(
            onRefresh: () async {
              if (user != null) {
                await Future.wait([
                  provider.fetchTransactions(user.id),
                  if (ext != null) ext.loadForUser(user.id),
                ]);
              }
            },
            color: AppColors.primary,
            child: ResponsivePageContainer(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (_isDemoAccount(user)) ...[
                    Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF451A03) : const Color(0xFFFFFBEB),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark ? const Color(0xFFB45309) : const Color(0xFFFDE68A),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.science_outlined,
                            size: 17,
                            color: isDark ? const Color(0xFFFCD34D) : const Color(0xFFD97706),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Demo Mode · Sample MYR ledger',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: isDark ? const Color(0xFFFDE68A) : const Color(0xFF92400E),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          TextButton.icon(
                            onPressed: () => _resetDemoDataset(context, user),
                            icon: const Icon(Icons.restart_alt, size: 15),
                            label: const Text('Reset', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold)),
                            style: TextButton.styleFrom(
                              foregroundColor: isDark ? const Color(0xFFFCD34D) : const Color(0xFFB45309),
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  // 1. Total Balance Summary Card (tappable -> Wallets & Assets breakdown)
                  Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                    child: InkWell(
                      key: const Key('total_balance_card_tap'),
                      borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                      onTap: () => Navigator.of(context).pushNamed('/wallets'),
                      child: Ink(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppTheme.cardPadding),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [AppColors.primary, AppColors.primaryContainer],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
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
                                    ? 'TOTAL AVAILABLE BALANCE'
                                    : 'NET BALANCE (${DateFormat('MMM yyyy').format(provider.selectedMonth!).toUpperCase()})',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  letterSpacing: 0.7,
                                  color: AppColors.primaryFixedDim,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                InkWell(
                                  onTap: () => setState(() => _hideBalance = !_hideBalance),
                                  borderRadius: BorderRadius.circular(16),
                                  child: Padding(
                                    padding: const EdgeInsets.all(4),
                                    child: Icon(
                                      _hideBalance
                                          ? Icons.visibility_off_outlined
                                          : Icons.visibility_outlined,
                                      size: 16,
                                      color: Colors.white.withValues(alpha: 0.85),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF10B981).withValues(alpha: 0.22),
                                    borderRadius: BorderRadius.circular(AppTheme.pillBorderRadius),
                                    border: Border.all(
                                      color: const Color(0xFF34D399).withValues(alpha: 0.5),
                                    ),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      CircleAvatar(
                                        radius: 3,
                                        backgroundColor: Color(0xFF34D399),
                                      ),
                                      SizedBox(width: 5),
                                      Text(
                                        'Active',
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Color(0xFF6EE7B7),
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        // Full-width balance row (zero truncation)
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _hideBalance ? 'RM ••••••' : currencyFormat.format(totalBalance),
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              letterSpacing: -0.5,
                              fontFeatures: [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        // Savings rate + Wallets & Assets Pill Row
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                totalIncome > 0
                                    ? '${(((totalIncome - totalExpense) / totalIncome) * 100).clamp(0, 100).toStringAsFixed(0)}% saved'
                                    : 'Healthy balance',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFBFDBFE),
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: Colors.white.withValues(alpha: 0.25),
                                ),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.account_balance_wallet_outlined,
                                    size: 12,
                                    color: Colors.white,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    'Wallets & Assets',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(width: 2),
                                  Icon(
                                    Icons.chevron_right_rounded,
                                    size: 14,
                                    color: Colors.white,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Income & Expense Breakdown Pills
                        Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(AppTheme.inputBorderRadius),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: AppColors.secondaryFixed.withValues(alpha: 0.2),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.arrow_downward, color: AppColors.secondaryFixed, size: 14),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Income',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(fontSize: 11, color: AppColors.primaryFixedDim),
                                          ),
                                          Text(
                                            currencyFormat.format(totalIncome),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white),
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
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(AppTheme.inputBorderRadius),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: AppColors.alertCoral.withValues(alpha: 0.25),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(Icons.arrow_upward, color: Color(0xFFFF8A80), size: 14),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Expenses',
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(fontSize: 11, color: AppColors.primaryFixedDim),
                                          ),
                                          Text(
                                            currencyFormat.format(totalExpense),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white),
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
                    ),
                  ),
                  const SizedBox(height: 20),

                  // 2. Quick Services — Balanced 3-Column Grid (Option A matching Web)
                  Row(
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
                            color: titleColor,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '3 Core Modules',
                        style: TextStyle(
                          fontSize: 11,
                          color: mutedColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  Row(
                    children: [
                      Expanded(
                        child: _buildQuickActionButton(
                          title: 'Investing',
                          subtitle: 'Moomoo · 7PM EOD',
                          icon: Icons.candlestick_chart_rounded,
                          iconColor: isDark ? AppColors.secondaryFixed : AppColors.secondary,
                          backgroundColor: isDark
                              ? AppColors.secondary.withValues(alpha: 0.22)
                              : AppColors.growthMintSubtle,
                          onTap: () => Navigator.of(context).pushNamed('/investing'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildQuickActionButton(
                          title: 'Card Wallet',
                          subtitle: 'Cards & limits',
                          icon: Icons.credit_card_rounded,
                          iconColor: accentColor,
                          backgroundColor: AppColors.primaryFixedDim.withValues(alpha: isDark ? 0.16 : 0.3),
                          onTap: () => Navigator.of(context).pushNamed('/cards'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildQuickActionButton(
                          title: 'Simulator',
                          subtitle: 'Can I buy?',
                          icon: Icons.science_outlined,
                          iconColor: isDark ? const Color(0xFFFDBA74) : const Color(0xFFE65100),
                          backgroundColor: const Color(0xFFF97316).withValues(alpha: isDark ? 0.2 : 0.12),
                          onTap: () => _openCanIBuyRadar(
                            context,
                            totalBalance: totalBalance,
                            totalIncome: totalIncome,
                            totalExpense: totalExpense,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ActionChip(
                          avatar: const Icon(Icons.auto_awesome, size: 15, color: AppColors.primary),
                          label: const Text('Ask AI', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
                          onPressed: () => Navigator.of(context).pushNamed('/ai-chat'),
                          visualDensity: VisualDensity.compact,
                        ),
                        const SizedBox(width: 8),
                        ActionChip(
                          avatar: const Icon(Icons.call_split_rounded, size: 15, color: AppColors.secondary),
                          label: const Text('Split Bill', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
                          onPressed: () => Navigator.of(context).pushNamed('/split-bill'),
                          visualDensity: VisualDensity.compact,
                        ),
                        const SizedBox(width: 8),
                        ActionChip(
                          avatar: const Icon(Icons.assessment_outlined, size: 15, color: AppColors.primary),
                          label: const Text('Reports & Export', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
                          onPressed: () => Navigator.of(context).pushNamed('/report-preview'),
                          visualDensity: VisualDensity.compact,
                        ),
                        const SizedBox(width: 8),
                        ActionChip(
                          avatar: const Icon(Icons.document_scanner_outlined, size: 15, color: AppColors.secondary),
                          label: const Text('Scan Receipt', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600)),
                          onPressed: () => Navigator.of(context).pushNamed('/receipt-scanner'),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 3. Purchase Insights Banner (matching Web Home layout)
                  const AiPurchaseInsightCard(),
                  const SizedBox(height: 16),

                  // 4. Search & Filter Bar (Unified Light/Dark Theme)
                  Container(
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                      border: Border.all(color: cardBorder),
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (val) => provider.setSearchQuery(val),
                      style: TextStyle(fontSize: 13, color: titleColor),
                      decoration: InputDecoration(
                        filled: false,
                        hintText: 'Search transactions by description...',
                        hintStyle: TextStyle(color: mutedColor, fontSize: 13),
                        prefixIcon: Icon(Icons.search, size: 20, color: mutedColor),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: Icon(Icons.clear, size: 18, color: mutedColor),
                                onPressed: () {
                                  _searchController.clear();
                                  provider.setSearchQuery('');
                                },
                              )
                            : null,
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Month Filter Bar (AIO-100, Unified Light/Dark Theme)
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Previous Month',
                        visualDensity: VisualDensity.compact,
                        onPressed: provider.previousMonth,
                        icon: Icon(Icons.chevron_left, size: 20, color: accentColor),
                      ),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: cardBg,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: provider.selectedMonth != null
                                  ? accentColor.withValues(alpha: 0.55)
                                  : cardBorder,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.calendar_month, size: 15, color: accentColor),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  provider.selectedMonth == null
                                      ? 'All Months'
                                      : DateFormat('MMMM yyyy').format(provider.selectedMonth!),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: titleColor,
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
                        icon: Icon(Icons.chevron_right, size: 20, color: accentColor),
                      ),
                      if (provider.selectedMonth != null)
                        TextButton(
                          onPressed: () => provider.setMonthFilter(null),
                          child: Text('All', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: accentColor)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Category Filter Horizontal Scroll (Unified Light/Dark Theme)
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: const Text('All Categories'),
                            selected: provider.selectedCategory == null,
                            backgroundColor: cardBg,
                            selectedColor: isDark ? const Color(0xFF2563EB) : AppColors.primary,
                            side: BorderSide(color: cardBorder),
                            checkmarkColor: Colors.white,
                            labelStyle: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: provider.selectedCategory == null ? Colors.white : titleColor,
                            ),
                            onSelected: (_) => provider.setCategoryFilter(null),
                          ),
                        ),
                        ...CategoryItem.defaultCategories.map((cat) {
                          final isSelected = provider.selectedCategory == cat.id;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: FilterChip(
                              avatar: Icon(cat.icon, size: 14, color: isSelected ? Colors.white : cat.color),
                              label: Text(cat.name),
                              selected: isSelected,
                              backgroundColor: cardBg,
                              selectedColor: cat.color,
                              side: BorderSide(color: isSelected ? cat.color : cardBorder),
                              checkmarkColor: Colors.white,
                              labelStyle: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: isSelected ? Colors.white : titleColor,
                              ),
                              onSelected: (_) {
                                provider.setCategoryFilter(isSelected ? null : cat.id);
                              },
                            ),
                          );
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Trip Groups Strip (synced with Supabase & Web)
                  if (ext != null) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.flight_takeoff, size: 17, color: AppColors.primary),
                            const SizedBox(width: 6),
                            Text(
                              'Trip Groups (${ext.trips.length})',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: isDark ? const Color(0xFFF1F5F9) : AppColors.onSurface,
                              ),
                            ),
                          ],
                        ),
                        TextButton.icon(
                          onPressed: () => _openCreateTripDialog(),
                          icon: const Icon(Icons.add, size: 15),
                          label: const Text('New Trip', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                      ],
                    ),
                    if (ext.trips.isEmpty)
                      InkWell(
                        onTap: () => _openCreateTripDialog(),
                        borderRadius: BorderRadius.circular(14),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                          ),
                          child: const Text(
                            'Group advance bookings into a Trip (e.g. "Japan27") — stays in monthly view & rolls up total.',
                            style: TextStyle(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.w600),
                          ),
                        ),
                      )
                    else
                      SizedBox(
                        height: 82,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: ext.trips.length,
                          separatorBuilder: (_, __) => const SizedBox(width: 10),
                          itemBuilder: (_, idx) {
                            final trip = ext.trips[idx];
                            final stats = ext.computeTripStats(trip.id, provider.transactions);
                            return InkWell(
                              onTap: () => _openTripDetailSheet(trip),
                              borderRadius: BorderRadius.circular(14),
                              child: Container(
                                width: 170,
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withValues(alpha: isDark ? 0.2 : 0.06),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: AppColors.primary.withValues(alpha: 0.25)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(trip.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800)),
                                    Text(currencyFormat.format(stats.total), style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppColors.primary)),
                                    Text('${stats.count} · ${stats.dateSpan}', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    if (tripExpenseInView > 0 || _excludeTripsInView) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.06),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                _excludeTripsInView
                                    ? 'Trips pulled out (${currencyFormat.format(tripExpenseInView)})'
                                    : 'Includes ${currencyFormat.format(tripExpenseInView)} in Trips',
                                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                              ),
                            ),
                            TextButton(
                              onPressed: () => setState(() => _excludeTripsInView = !_excludeTripsInView),
                              child: Text(_excludeTripsInView ? 'Include trips' : 'Pull out trips', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),
                  ],

                  // 5. Section Header: Recent Transactions (Clean Header + Working View All)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Recent Transactions',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: titleColor),
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (provider.selectedCategory != null ||
                              provider.selectedMonth != null ||
                              provider.searchQuery.isNotEmpty)
                            TextButton(
                              onPressed: () {
                                _searchController.clear();
                                provider.clearFilters();
                              },
                              child: Text('Clear Filter', style: TextStyle(fontSize: 12, color: accentColor)),
                            ),
                          TextButton(
                            key: const Key('recent_tx_view_all_btn'),
                            onPressed: () {
                              _searchController.clear();
                              provider.clearFilters();
                              showModalBottomSheet<void>(
                                context: context,
                                isScrollControlled: true,
                                backgroundColor: isDark ? AppColors.darkCard : Colors.white,
                                shape: const RoundedRectangleBorder(
                                  borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
                                ),
                                builder: (sheetCtx) {
                                  final allList = provider.transactions;
                                  return DraggableScrollableSheet(
                                    initialChildSize: 0.85,
                                    minChildSize: 0.5,
                                    maxChildSize: 0.95,
                                    expand: false,
                                    builder: (_, scrollCtrl) => SafeArea(
                                      child: Column(
                                        children: [
                                          Padding(
                                            padding: const EdgeInsets.fromLTRB(16, 14, 8, 8),
                                            child: Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    'All Transactions',
                                                    style: TextStyle(
                                                      fontSize: 17,
                                                      fontWeight: FontWeight.bold,
                                                      color: titleColor,
                                                    ),
                                                  ),
                                                ),
                                                IconButton(
                                                  onPressed: () => Navigator.of(sheetCtx).pop(),
                                                  icon: Icon(Icons.close, color: mutedColor),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Divider(height: 1, color: cardBorder),
                                          Expanded(
                                            child: allList.isEmpty
                                                ? Center(
                                                    child: Text(
                                                      'No transactions recorded yet.',
                                                      style: TextStyle(color: mutedColor),
                                                    ),
                                                  )
                                                : ListView.builder(
                                                    controller: scrollCtrl,
                                                    padding: const EdgeInsets.all(14),
                                                    itemCount: allList.length,
                                                    itemBuilder: (_, idx) {
                                                      final tx = allList[idx];
                                                      final sp = ext?.computeTxNetSummary(tx);
                                                      final hasPb = sp != null && sp.receivedTotal > 0;
                                                      return TransactionCard(
                                                        transaction: tx,
                                                        displayAmount: (tx.isExpense && sp != null) ? sp.netAmount : null,
                                                        grossPaidAmount: (tx.isExpense && hasPb) ? sp.paidAmount : null,
                                                        onEdit: () {
                                                          Navigator.of(sheetCtx).pop();
                                                          _openEditTransactionDialog(tx);
                                                        },
                                                        onDelete: () {
                                                          Navigator.of(sheetCtx).pop();
                                                          _confirmDeleteTransaction(tx);
                                                        },
                                                      );
                                                    },
                                                  ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              );
                            },
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text('View all', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: accentColor)),
                                Icon(Icons.chevron_right, size: 16, color: accentColor),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // 6. Transaction Dynamic List or Empty State
                  if (provider.isLoading)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: CircularProgressIndicator(color: accentColor),
                      ),
                    )
                  else if (transactions.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
                      margin: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                        border: Border.all(color: cardBorder),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: isDark ? AppColors.darkSurfaceHigh : AppColors.surfaceContainerHigh,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.receipt_long_outlined, size: 28, color: mutedColor),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No transactions recorded',
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: titleColor),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Tap the centered "+" button below to record your daily income or expenses.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 12, color: mutedColor),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton.icon(
                            onPressed: () => Navigator.of(context).pushNamed('/add-transaction'),
                            icon: const Icon(Icons.add, size: 16),
                            label: const Text('Add Transaction'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: isDark ? const Color(0xFF2563EB) : AppColors.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    RepaintBoundary(
                      child: ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: transactions.length,
                        itemBuilder: (context, index) {
                          final item = transactions[index];
                          final trip = ext?.getTripForTx(item.id);
                          final split = ext?.computeTxNetSummary(item);
                          final hasPb = split != null && split.receivedTotal > 0;
                          final isEq = split?.record?.isEqual == true;
                          final pbText = hasPb
                              ? 'Back ${currencyFormat.format(split.receivedTotal)}'
                              : (isEq
                                  ? '÷${split!.record!.peopleCount} · ${currencyFormat.format(split.equalShare)}/ea'
                                  : null);
                          return TransactionCard(
                            transaction: item,
                            displayAmount: (item.isExpense && split != null) ? split.netAmount : null,
                            grossPaidAmount: (item.isExpense && hasPb) ? split.paidAmount : null,
                            tripName: trip?.name,
                            onTapTrip: trip != null ? () => _openTripDetailSheet(trip) : null,
                            onAssignTrip: (item.isExpense && trip == null && ext != null)
                                ? () => _openQuickAssignTripSheet(item)
                                : null,
                            paybackBadgeText: pbText,
                            onTapPayback: (item.isExpense && ext != null)
                                ? () => _openQuickPaybackSheet(item)
                                : null,
                            onSplitBill: item.isExpense
                                ? () => Navigator.of(context).push(
                                      MaterialPageRoute<void>(
                                        builder: (_) => SplitBillScreen(initialTransaction: item),
                                      ),
                                    )
                                : null,
                            onEdit: () => _openEditTransactionDialog(item),
                            onDelete: () => _confirmDeleteTransaction(item),
                          );
                        },
                      ),
                    ),

                  const SizedBox(height: 16),
                  MonthlyCategoryBreakdownCard(
                    transactions: provider.transactions,
                    isLoading: provider.isLoading,
                    errorMessage: provider.errorMessage,
                    onRetry: user == null
                        ? null
                        : () => provider.fetchTransactions(user.id),
                  ),

                  // Generous bottom scroll clearance above bottom navigation bar
                  const SizedBox(height: 112),
                ],
              ),
            ),
          );
          },
        ),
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
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF131C31) : AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
          border: Border.all(
            color: isDark ? const Color(0xFF1E293B) : AppColors.borderNeutral,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.16 : 0.02),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 34,
              height: 34,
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
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.bold,
                color: isDark ? const Color(0xFFF1F5F9) : AppColors.onSurface,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                color: isDark ? const Color(0xFF94A3B8) : AppColors.textMuted,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// AIO-105: Expandable transaction details card UI.
