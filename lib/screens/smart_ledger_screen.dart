import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/smart_ledger_models.dart';
import '../models/transaction_record.dart';
import '../providers/smart_ledger_provider.dart';
import '../providers/transaction_provider.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/responsive_page_container.dart';

class SmartLedgerScreen extends StatefulWidget {
  final int initialTab;

  const SmartLedgerScreen({super.key, this.initialTab = 0});

  @override
  State<SmartLedgerScreen> createState() => _SmartLedgerScreenState();
}

class _SmartLedgerScreenState extends State<SmartLedgerScreen> {
  String? _loadedForUser;
  final NumberFormat _money = NumberFormat('#,##0.00');

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    try {
      final uid = context.read<AuthService>().currentUser?.id ?? 'guest';
      if (_loadedForUser != uid) {
        _loadedForUser = uid;
        context.read<SmartLedgerProvider>().loadForUser(uid);
      }
    } on ProviderNotFoundException {
      // Allow isolated widget testing without AuthService.
    }
  }

  List<TransactionRecord> _readTransactions(BuildContext context) {
    try {
      return Provider.of<TransactionProvider>(context).transactions;
    } on ProviderNotFoundException {
      return const [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final ledger = context.watch<SmartLedgerProvider>();
    final transactions = _readTransactions(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return DefaultTabController(
      length: 4,
      initialIndex: widget.initialTab.clamp(0, 3),
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Smart Ledger Hub',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.center,
            labelColor: isDark ? Colors.white : AppColors.primary,
            unselectedLabelColor: AppColors.textMuted,
            indicatorColor: isDark ? AppColors.primaryFixedDim : AppColors.primary,
            tabs: const [
              Tab(icon: Icon(Icons.flight_takeoff_rounded, size: 18), text: 'Trips'),
              Tab(icon: Icon(Icons.group_rounded, size: 18), text: 'Paybacks'),
              Tab(icon: Icon(Icons.sync_alt_rounded, size: 18), text: 'Accounts'),
              Tab(icon: Icon(Icons.show_chart_rounded, size: 18), text: 'Moomoo'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildTripsTab(context, ledger, transactions, isDark),
            _buildPaybacksTab(context, ledger, transactions, isDark),
            _buildAccountsTab(context, ledger, transactions, isDark),
            _buildPortfolioTab(context, ledger, isDark),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // TAB 1 — Trips & Monthly Pull-Out
  // ===========================================================================
  Widget _buildTripsTab(
    BuildContext context,
    SmartLedgerProvider ledger,
    List<TransactionRecord> transactions,
    bool isDark,
  ) {
    final now = DateTime.now();
    final adjusted = SmartLedgerCalculator.computeAdjustedMonthlyExpense(
      transactions: transactions,
      month: now,
      trips: ledger.trips,
      offsets: ledger.offsets,
      excludeTrips: ledger.excludeTripsFromMonthly,
      applyReimbursements: ledger.applyReimbursementsToMonthly,
    );

    return ResponsivePageContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _surfaceCard(
            isDark: isDark,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${DateFormat('MMMM yyyy').format(now)} Expense View',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _miniMetric('Raw Spend', 'RM ${_money.format(adjusted.rawExpense)}', AppColors.textMuted),
                    _miniMetric('Pulled to Trips', '-RM ${_money.format(adjusted.tripExcludedAmount)}', AppColors.primary),
                    _miniMetric('Daily Net', 'RM ${_money.format(adjusted.adjustedPersonalExpense)}', AppColors.secondary),
                  ],
                ),
                const Divider(height: 20),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Exclude Trip spending from monthly view', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                  subtitle: const Text('Keep booking-month cashflow intact while viewing clean daily spend.', style: TextStyle(fontSize: 11)),
                  value: ledger.excludeTripsFromMonthly,
                  onChanged: ledger.setExcludeTripsFromMonthly,
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => _showCreateTripDialog(context, ledger),
            icon: const Icon(Icons.add_rounded),
            label: const Text('New Trip / Event'),
          ),
          const SizedBox(height: 14),
          if (ledger.trips.isEmpty)
            _emptyBox(
              icon: Icons.flight_takeoff_rounded,
              title: 'No trips yet',
              subtitle: 'Book flights normally this month, then assign them to a Trip (e.g., "Feb Japan Trip") to pull them out of daily spending.',
              isDark: isDark,
            )
          else
            ...ledger.trips.map((trip) {
              final total = adjusted.tripTotalSpend[trip.id] ?? 0.0;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _surfaceCard(
                  isDark: isDark,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.luggage_rounded, color: AppColors.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              trip.name,
                              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                            ),
                          ),
                          Text(
                            'RM ${_money.format(total)}',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                          IconButton(
                            tooltip: 'Delete trip',
                            icon: const Icon(Icons.delete_outline, color: AppColors.alertCoral, size: 19),
                            onPressed: () => ledger.deleteTrip(trip.id),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${trip.transactionIds.length} tagged transaction(s) • '
                        '${trip.excludeFromMonthlyBudget ? 'Pulled out of monthly view' : 'Included in monthly view'}',
                        style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () => _showAssignTripTransactionsDialog(context, ledger, trip, transactions),
                            icon: const Icon(Icons.checklist_rounded, size: 16),
                            label: const Text('Assign Transactions', style: TextStyle(fontSize: 12)),
                          ),
                          FilterChip(
                            label: const Text('Pull out', style: TextStyle(fontSize: 11.5)),
                            selected: trip.excludeFromMonthlyBudget,
                            onSelected: (_) => ledger.toggleTripExclude(trip.id),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  // ===========================================================================
  // TAB 2 — Linked Paybacks (40 - 29 = 11)
  // ===========================================================================
  Widget _buildPaybacksTab(
    BuildContext context,
    SmartLedgerProvider ledger,
    List<TransactionRecord> transactions,
    bool isDark,
  ) {
    final totalPaid = ledger.offsets.fold(0.0, (s, o) => s + o.paidAmount);
    final totalRecovered = ledger.offsets.fold(0.0, (s, o) => s + o.totalRecovered);
    final totalNet = ledger.offsets.fold(0.0, (s, o) => s + o.netPersonalExpense);
    final totalPending = ledger.offsets.fold(0.0, (s, o) => s + o.pendingRecovery);

    return ResponsivePageContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _surfaceCard(
            isDark: isDark,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Reimbursement Summary (Paid − Recovered = Net)',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _miniMetric('Paid', 'RM ${_money.format(totalPaid)}', AppColors.textMuted),
                    _miniMetric('Recovered', '-RM ${_money.format(totalRecovered)}', AppColors.secondary),
                    _miniMetric('Your Net', 'RM ${_money.format(totalNet)}', AppColors.primary),
                    _miniMetric('Still Owed', 'RM ${_money.format(totalPending)}', AppColors.alertCoral),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => _showCreateOffsetDialog(context, ledger, transactions),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Track Shared / Advance Payment'),
          ),
          const SizedBox(height: 14),
          if (ledger.offsets.isEmpty)
            _emptyBox(
              icon: Icons.group_rounded,
              title: 'No paybacks tracked yet',
              subtitle: 'Example: Log Paid RM 40.00, then add Recovered RM 29.00 — FinWise calculates your net RM 11.00 automatically.',
              isDark: isDark,
            )
          else
            ...ledger.offsets.map(
              (offset) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _surfaceCard(
                  isDark: isDark,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              offset.transactionTitle,
                              style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.bold),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: offset.isSettled
                                  ? AppColors.growthMintSubtle
                                  : AppColors.alertCoralSubtle,
                              borderRadius: BorderRadius.circular(AppTheme.pillBorderRadius),
                            ),
                            child: Text(
                              offset.isSettled
                                  ? 'Settled'
                                  : 'Owed RM ${_money.format(offset.pendingRecovery)}',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold,
                                color: offset.isSettled
                                    ? AppColors.secondary
                                    : AppColors.alertCoral,
                              ),
                            ),
                          ),
                          IconButton(
                            tooltip: 'Delete payback tracker',
                            icon: const Icon(Icons.delete_outline, color: AppColors.alertCoral, size: 19),
                            onPressed: () => ledger.deleteReimbursementOffset(offset.id),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Paid RM ${_money.format(offset.paidAmount)} − Recovered RM ${_money.format(offset.totalRecovered)} = Net RM ${_money.format(offset.netPersonalExpense)}',
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: AppColors.primary),
                      ),
                      if (offset.entries.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        ...offset.entries.map(
                          (e) => Text(
                            '• ${e.payerName}: +RM ${_money.format(e.amount)} → ${e.accountName}',
                            style: const TextStyle(fontSize: 11.5, color: AppColors.secondary),
                          ),
                        ),
                      ],
                      const SizedBox(height: 8),
                      OutlinedButton.icon(
                        onPressed: () => _showAddPaybackEntryDialog(context, ledger, offset),
                        icon: const Icon(Icons.payments_outlined, size: 16),
                        label: const Text('Add Received Payback', style: TextStyle(fontSize: 12)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ===========================================================================
  // TAB 3 — Accounts, Internal Transfers & AI Reconciliation
  // ===========================================================================
  Widget _buildAccountsTab(
    BuildContext context,
    SmartLedgerProvider ledger,
    List<TransactionRecord> transactions,
    bool isDark,
  ) {
    final balances = SmartLedgerCalculator.computeAccountBalances(
      transactions: transactions,
      transfers: ledger.transfers,
      offsets: ledger.offsets,
      openingBalances: ledger.openingBalances,
    );
    final totalCash = balances.fold(0.0, (s, b) => s + b.computedBalance);

    return ResponsivePageContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _surfaceCard(
            isDark: isDark,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Total Tracked Cash Across Accounts', style: TextStyle(fontSize: 12, color: AppColors.textMuted)),
                      const SizedBox(height: 4),
                      Text(
                        'RM ${_money.format(totalCash)}',
                        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.primary),
                      ),
                      const Text('Internal transfers never inflate income/expense.', style: TextStyle(fontSize: 11, color: AppColors.textMuted)),
                    ],
                  ),
                ),
                FilledButton.icon(
                  onPressed: () => _showTransferDialog(context, ledger, balances.map((b) => b.accountName).toList()),
                  icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                  label: const Text('Transfer'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ...balances.map(
            (b) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: _surfaceCard(
                isDark: isDark,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.account_balance_wallet_outlined, size: 19, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(b.accountName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                        ),
                        Text(
                          'RM ${_money.format(b.computedBalance)}',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: b.computedBalance < 0 ? AppColors.alertCoral : AppColors.secondary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Open RM ${_money.format(b.openingBalance)} • In +${_money.format(b.inflow + b.reimbursementsIn)} • Out -${_money.format(b.outflow)} • Trf Net ${(b.transfersIn - b.transfersOut) >= 0 ? '+' : ''}${_money.format(b.transfersIn - b.transfersOut)}',
                      style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 8,
                      children: [
                        TextButton.icon(
                          onPressed: () => _showOpeningBalanceDialog(context, ledger, b.accountName, b.openingBalance),
                          icon: const Icon(Icons.edit_outlined, size: 15),
                          label: const Text('Set Opening', style: TextStyle(fontSize: 11.5)),
                        ),
                        TextButton.icon(
                          onPressed: () => _showReconcileDialog(context, ledger, b, transactions),
                          icon: const Icon(Icons.psychology_outlined, size: 15),
                          label: const Text('Reconcile / Ask AI', style: TextStyle(fontSize: 11.5)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (ledger.transfers.isNotEmpty) ...[
            const SizedBox(height: 10),
            const Text('Recent Internal Transfers', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            ...ledger.transfers.take(10).map(
              (tr) => ListTile(
                dense: true,
                leading: const Icon(Icons.swap_horiz_rounded, color: AppColors.primary),
                title: Text('${tr.fromAccount} → ${tr.toAccount}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                subtitle: Text(DateFormat('d MMM yyyy').format(tr.date), style: const TextStyle(fontSize: 11)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('RM ${_money.format(tr.amount)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, size: 16),
                      onPressed: () => ledger.deleteAccountTransfer(tr.id),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ===========================================================================
  // TAB 4 — Moomoo EOD Investment Portfolio
  // ===========================================================================
  Widget _buildPortfolioTab(
    BuildContext context,
    SmartLedgerProvider ledger,
    bool isDark,
  ) {
    final summary = SmartLedgerCalculator.computePortfolioSummary(
      holdings: ledger.holdings,
      usdToMyrRate: ledger.usdToMyrRate,
    );

    return ResponsivePageContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _surfaceCard(
            isDark: isDark,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text('Moomoo Portfolio (EOD Daily Close)', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold)),
                    ),
                    OutlinedButton.icon(
                      onPressed: ledger.isSyncingEod
                          ? null
                          : () => ledger.refreshEodPrices(force: true),
                      icon: ledger.isSyncingEod
                          ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(Icons.refresh_rounded, size: 16),
                      label: const Text('Sync EOD', style: TextStyle(fontSize: 11.5)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  'RM ${_money.format(summary.totalMarketValueMyr)}',
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: AppColors.primary),
                ),
                const SizedBox(height: 4),
                Text(
                  'Unrealized P&L: ${summary.totalUnrealizedPnLMyr >= 0 ? '+' : ''}RM ${_money.format(summary.totalUnrealizedPnLMyr)} (${summary.returnPercent.toStringAsFixed(2)}%) • FX 1 USD = RM ${ledger.usdToMyrRate.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w600,
                    color: summary.totalUnrealizedPnLMyr >= 0
                        ? AppColors.secondary
                        : AppColors.alertCoral,
                  ),
                ),
                if (ledger.lastEodSyncAt != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'Last synced: ${DateFormat('d MMM yyyy, h:mm a').format(ledger.lastEodSyncAt!)}',
                      style: const TextStyle(fontSize: 10.5, color: AppColors.textMuted),
                    ),
                  ),
                if (ledger.statusMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      ledger.statusMessage!,
                      style: const TextStyle(fontSize: 11, color: AppColors.primary),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: () => _showAddHoldingDialog(context, ledger),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add Moomoo Holding'),
          ),
          const SizedBox(height: 14),
          if (ledger.holdings.isEmpty)
            _emptyBox(
              icon: Icons.show_chart_rounded,
              title: 'No investment holdings yet',
              subtitle: 'Add US (e.g., AAPL, NVDA, VOO) or Bursa (e.g., 1155.KL) stocks. Prices refresh once at daily market close — isolated from daily spending.',
              isDark: isDark,
            )
          else
            ...ledger.holdings.map(
              (h) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _surfaceCard(
                  isDark: isDark,
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${h.symbol} • ${h.name}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              '${h.shares} sh @ ${h.currency} ${h.avgCost.toStringAsFixed(2)} • Close ${h.currency} ${h.effectivePrice.toStringAsFixed(2)}',
                              style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${h.currency} ${_money.format(h.marketValue)}',
                            style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            '${h.unrealizedPnL >= 0 ? '+' : ''}${h.currency} ${_money.format(h.unrealizedPnL)} (${h.unrealizedPnLPercent.toStringAsFixed(1)}%)',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: h.unrealizedPnL >= 0
                                  ? AppColors.secondary
                                  : AppColors.alertCoral,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete_outline, color: AppColors.alertCoral, size: 18),
                        onPressed: () => ledger.deleteHolding(h.id),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ===========================================================================
  // Helper UI Builders & Dialogs
  // ===========================================================================
  Widget _surfaceCard({required bool isDark, required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF131C31) : Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
        border: Border.all(
          color: isDark ? const Color(0xFF1E293B) : AppColors.borderNeutral,
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: child,
      ),
    );
  }

  Widget _miniMetric(String label, String value, Color color) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 10, color: AppColors.textMuted)),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: color)),
          ),
        ],
      ),
    );
  }

  Widget _emptyBox({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isDark,
  }) {
    return _surfaceCard(
      isDark: isDark,
      child: Column(
        children: [
          Icon(icon, size: 38, color: AppColors.primary.withValues(alpha: 0.45)),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 4),
          Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: AppColors.textMuted, height: 1.4)),
        ],
      ),
    );
  }

  Future<void> _showCreateTripDialog(BuildContext context, SmartLedgerProvider ledger) async {
    final nameCtrl = TextEditingController();
    bool exclude = true;
    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('New Trip / Event'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Trip / Event Name (e.g., Feb Japan Trip)')),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: exclude,
                onChanged: (v) => setLocal(() => exclude = v ?? true),
                title: const Text('Pull out of monthly expense', style: TextStyle(fontSize: 12.5)),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                if (nameCtrl.text.trim().isNotEmpty) {
                  ledger.addTrip(name: nameCtrl.text, excludeFromMonthlyBudget: exclude);
                  Navigator.pop(ctx);
                }
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
    nameCtrl.dispose();
  }

  Future<void> _showAssignTripTransactionsDialog(
    BuildContext context,
    SmartLedgerProvider ledger,
    SmartTrip trip,
    List<TransactionRecord> transactions,
  ) async {
    final expenses = transactions.where((t) => t.isExpense).toList();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.65,
          builder: (ctx, controller) => Consumer<SmartLedgerProvider>(
            builder: (ctx, state, _) {
              final currentTrip = state.trips.firstWhere((t) => t.id == trip.id, orElse: () => trip);
              return ListView(
                controller: controller,
                padding: const EdgeInsets.all(16),
                children: [
                  Text('Assign Expenses to "${trip.name}"', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  if (expenses.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('No expenses recorded yet.'),
                    )
                  else
                    ...expenses.map(
                      (tx) => CheckboxListTile(
                        value: currentTrip.transactionIds.contains(tx.id),
                        onChanged: (_) => state.toggleTransactionInTrip(trip.id, tx.id),
                        title: Text(tx.title, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                        subtitle: Text('${DateFormat('d MMM yyyy').format(tx.date)} • RM ${_money.format(tx.amount)}', style: const TextStyle(fontSize: 11.5)),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _showCreateOffsetDialog(
    BuildContext context,
    SmartLedgerProvider ledger,
    List<TransactionRecord> transactions,
  ) async {
    final titleCtrl = TextEditingController();
    final paidCtrl = TextEditingController(text: '40');
    final expectedCtrl = TextEditingController(text: '29');
    String? linkedTxId;
    final expenses = transactions.where((t) => t.isExpense).toList();

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Track Shared Payment'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (expenses.isNotEmpty)
                  DropdownButtonFormField<String?>(
                    initialValue: linkedTxId,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Link Existing Expense (optional)'),
                    items: [
                      const DropdownMenuItem(value: null, child: Text('Manual / New Entry')),
                      ...expenses.take(30).map((t) => DropdownMenuItem(
                            value: t.id,
                            child: Text('${t.title} (RM ${_money.format(t.amount)})', overflow: TextOverflow.ellipsis),
                          )),
                    ],
                    onChanged: (val) {
                      setLocal(() {
                        linkedTxId = val;
                        if (val != null) {
                          final found = expenses.firstWhere((e) => e.id == val);
                          titleCtrl.text = found.title;
                          paidCtrl.text = found.amount.toStringAsFixed(2);
                        }
                      });
                    },
                  ),
                TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Description (e.g., Dinner for group)')),
                TextField(controller: paidCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Total You Paid (RM)')),
                TextField(controller: expectedCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Expected Others Owe (RM)')),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                final paid = double.tryParse(paidCtrl.text.trim()) ?? 0;
                final exp = double.tryParse(expectedCtrl.text.trim()) ?? 0;
                if (paid > 0) {
                  ledger.createReimbursementOffset(
                    transactionId: linkedTxId,
                    transactionTitle: titleCtrl.text,
                    paidAmount: paid,
                    expectedRecovery: exp,
                  );
                  Navigator.pop(ctx);
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    titleCtrl.dispose();
    paidCtrl.dispose();
    expectedCtrl.dispose();
  }

  Future<void> _showAddPaybackEntryDialog(
    BuildContext context,
    SmartLedgerProvider ledger,
    ReimbursementOffset offset,
  ) async {
    final payerCtrl = TextEditingController(text: 'Friend');
    final amtCtrl = TextEditingController(
      text: offset.pendingRecovery > 0 ? offset.pendingRecovery.toStringAsFixed(2) : '',
    );
    String account = 'TNG eWallet';

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Add Received Payback'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: payerCtrl, decoration: const InputDecoration(labelText: 'Paid by')),
              TextField(controller: amtCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Amount Received (RM)')),
              DropdownButtonFormField<String>(
                initialValue: account,
                decoration: const InputDecoration(labelText: 'Received Into Account'),
                items: SmartLedgerCalculator.defaultAccounts
                    .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                    .toList(),
                onChanged: (v) => setLocal(() => account = v ?? 'TNG eWallet'),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
                if (amt > 0) {
                  ledger.addReimbursementPayback(
                    offsetId: offset.id,
                    payerName: payerCtrl.text,
                    amount: amt,
                    accountName: account,
                  );
                  Navigator.pop(ctx);
                }
              },
              child: const Text('Record'),
            ),
          ],
        ),
      ),
    );
    payerCtrl.dispose();
    amtCtrl.dispose();
  }

  Future<void> _showTransferDialog(
    BuildContext context,
    SmartLedgerProvider ledger,
    List<String> accounts,
  ) async {
    final unique = accounts.toSet().toList();
    String fromAcc = unique.contains('MAE') ? 'MAE' : unique.first;
    String toAcc = unique.contains('TNG eWallet') ? 'TNG eWallet' : unique.last;
    if (fromAcc == toAcc && unique.length > 1) toAcc = unique[1];
    final amtCtrl = TextEditingController();
    final noteCtrl = TextEditingController();

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Internal Account Transfer'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                initialValue: fromAcc,
                decoration: const InputDecoration(labelText: 'From Account'),
                items: unique.map((a) => DropdownMenuItem(value: a, child: Text(a))).toList(),
                onChanged: (v) => setLocal(() => fromAcc = v ?? fromAcc),
              ),
              DropdownButtonFormField<String>(
                initialValue: toAcc,
                decoration: const InputDecoration(labelText: 'To Account'),
                items: unique.map((a) => DropdownMenuItem(value: a, child: Text(a))).toList(),
                onChanged: (v) => setLocal(() => toAcc = v ?? toAcc),
              ),
              TextField(controller: amtCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Amount (RM)')),
              TextField(controller: noteCtrl, decoration: const InputDecoration(labelText: 'Notes (optional)')),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                final amt = double.tryParse(amtCtrl.text.trim()) ?? 0;
                if (amt > 0 && fromAcc != toAcc) {
                  ledger.addAccountTransfer(
                    fromAccount: fromAcc,
                    toAccount: toAcc,
                    amount: amt,
                    notes: noteCtrl.text,
                  );
                  Navigator.pop(ctx);
                }
              },
              child: const Text('Transfer'),
            ),
          ],
        ),
      ),
    );
    amtCtrl.dispose();
    noteCtrl.dispose();
  }

  Future<void> _showOpeningBalanceDialog(
    BuildContext context,
    SmartLedgerProvider ledger,
    String accountName,
    double currentOpening,
  ) async {
    final ctrl = TextEditingController(text: currentOpening.toStringAsFixed(2));
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Opening Balance • $accountName'),
        content: TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
          decoration: const InputDecoration(labelText: 'Starting Balance (RM)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final val = double.tryParse(ctrl.text.trim());
              if (val != null && val.isFinite) {
                ledger.setOpeningBalance(accountName, val);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    ctrl.dispose();
  }

  Future<void> _showReconcileDialog(
    BuildContext context,
    SmartLedgerProvider ledger,
    AccountBalanceSummary summary,
    List<TransactionRecord> transactions,
  ) async {
    final actualCtrl = TextEditingController(text: summary.computedBalance.toStringAsFixed(2));
    ReconciliationResult? result;
    bool checking = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: Text('Reconcile • ${summary.accountName}'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('FinWise Ledger Balance: RM ${_money.format(summary.computedBalance)}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                TextField(
                  controller: actualCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                  decoration: const InputDecoration(labelText: 'Real App / Bank Balance (RM)'),
                ),
                const SizedBox(height: 12),
                if (checking)
                  const Center(child: Padding(padding: EdgeInsets.all(8), child: CircularProgressIndicator())),
                if (result != null) ...[
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: result!.matched
                          ? AppColors.growthMintSubtle
                          : AppColors.alertCoralSubtle,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(result!.summary, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        ...result!.clues.map(
                          (c) => Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text('• [${c.confidence.toUpperCase()}] ${c.title}: ${c.detail}', style: const TextStyle(fontSize: 11)),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(result!.disclaimer, style: const TextStyle(fontSize: 10, fontStyle: FontStyle.italic, color: AppColors.textMuted)),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Close')),
            FilledButton(
              onPressed: checking
                  ? null
                  : () async {
                      final actual = double.tryParse(actualCtrl.text.trim());
                      if (actual == null || !actual.isFinite) return;
                      setLocal(() => checking = true);
                      final r = await ledger.reconcileAccountWithAi(
                        accountName: summary.accountName,
                        ledgerBalance: summary.computedBalance,
                        actualBalance: actual,
                        transactions: transactions,
                      );
                      setLocal(() {
                        result = r;
                        checking = false;
                      });
                    },
              child: const Text('Check & Ask AI'),
            ),
          ],
        ),
      ),
    );
    actualCtrl.dispose();
  }

  Future<void> _showAddHoldingDialog(
    BuildContext context,
    SmartLedgerProvider ledger,
  ) async {
    final symCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    final shCtrl = TextEditingController();
    final costCtrl = TextEditingController();
    String currency = 'USD';

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Add Moomoo Holding'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: symCtrl, decoration: const InputDecoration(labelText: 'Ticker Symbol (e.g., AAPL, 1155.KL)')),
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Company / ETF Name (optional)')),
                TextField(controller: shCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Shares')),
                TextField(controller: costCtrl, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Average Cost')),
                DropdownButtonFormField<String>(
                  initialValue: currency,
                  decoration: const InputDecoration(labelText: 'Currency'),
                  items: const [
                    DropdownMenuItem(value: 'USD', child: Text('USD')),
                    DropdownMenuItem(value: 'MYR', child: Text('MYR')),
                  ],
                  onChanged: (v) => setLocal(() => currency = v ?? 'USD'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            FilledButton(
              onPressed: () {
                final shares = double.tryParse(shCtrl.text.trim()) ?? 0;
                final cost = double.tryParse(costCtrl.text.trim()) ?? 0;
                if (symCtrl.text.trim().isNotEmpty && shares >= 0 && cost >= 0) {
                  ledger.addOrUpdateHolding(
                    symbol: symCtrl.text,
                    name: nameCtrl.text,
                    shares: shares,
                    avgCost: cost,
                    currency: currency,
                  );
                  Navigator.pop(ctx);
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    symCtrl.dispose();
    nameCtrl.dispose();
    shCtrl.dispose();
    costCtrl.dispose();
  }
}
