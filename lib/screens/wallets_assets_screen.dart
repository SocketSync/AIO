import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/transaction_record.dart';
import '../providers/finwise_extensions_provider.dart';
import '../providers/transaction_provider.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../utils/math_expression_parser.dart';
import '../widgets/account_selector_field.dart';
import '../widgets/global_feedback.dart';
import '../widgets/responsive_page_container.dart';
import '../widgets/transaction_card.dart';
import 'add_transaction_screen.dart';

/// Persisted custom/pinned bank or wallet so users can see & record into
/// accounts (e.g. Maybank, RHB Bank, Wise) even before their first transaction.
class SavedWalletAccount {
  final String name;
  final String accountType;

  const SavedWalletAccount({
    required this.name,
    required this.accountType,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'accountType': accountType,
      };

  factory SavedWalletAccount.fromJson(Map<String, dynamic> json) {
    return SavedWalletAccount(
      name: (json['name'] ?? '').toString().trim(),
      accountType: (json['accountType'] ?? 'Bank').toString().trim(),
    );
  }
}

/// Aggregated balance and transaction list for a single liquid wallet.
class WalletAccountSummary {
  final String name;
  final String accountType;
  final double balance;
  final double totalIncome;
  final double totalExpense;
  final List<TransactionRecord> transactions;

  const WalletAccountSummary({
    required this.name,
    required this.accountType,
    required this.balance,
    required this.totalIncome,
    required this.totalExpense,
    required this.transactions,
  });
}

/// Pure calculator splitting liquid ledger transactions accurately across
/// Banks, E-Wallets, and Cash while strictly excluding Investing entries.
class WalletBalanceCalculator {
  static String normalizeWalletName(TransactionRecord tx) {
    final name = (tx.accountName ?? '').trim();
    if (name.isNotEmpty) return name;
    final type = (tx.accountType ?? '').trim();
    if (type.isNotEmpty) return type;
    return 'Cash';
  }

  static String normalizeAccountType(TransactionRecord tx, String resolvedName) {
    final type = (tx.accountType ?? '').trim();
    if (type.isNotEmpty) return type;
    return resolvedName.toLowerCase() == 'cash' ? 'Cash' : 'Bank';
  }

  static List<WalletAccountSummary> computeLiquidWallets({
    required List<TransactionRecord> transactions,
    FinWiseExtensionsProvider? ext,
    List<SavedWalletAccount> customWallets = const [],
  }) {
    final Map<String, _WalletAccumulator> buckets = {};

    for (final tx in transactions) {
      if (!tx.isLiquidLedgerTransaction) continue;
      final name = normalizeWalletName(tx);
      final type = normalizeAccountType(tx, name);
      final key = name.toLowerCase();
      final bucket = buckets.putIfAbsent(
        key,
        () => _WalletAccumulator(name: name, accountType: type),
      );
      if (tx.isIncome) {
        bucket.totalIncome =
            MathExpressionParser.round2(bucket.totalIncome + tx.amount);
      } else {
        final effective = ext != null ? ext.effectiveExpenseAmount(tx) : tx.amount;
        bucket.totalExpense =
            MathExpressionParser.round2(bucket.totalExpense + effective);
      }
      bucket.transactions.add(tx);
    }

    for (final saved in customWallets) {
      final cleanName = saved.name.trim();
      if (cleanName.isEmpty) continue;
      final key = cleanName.toLowerCase();
      buckets.putIfAbsent(
        key,
        () => _WalletAccumulator(
          name: cleanName,
          accountType: saved.accountType.trim().isNotEmpty
              ? saved.accountType.trim()
              : 'Bank',
        ),
      );
    }

    final summaries = buckets.values.map((b) {
      b.transactions.sort((a, c) => c.date.compareTo(a.date));
      return WalletAccountSummary(
        name: b.name,
        accountType: b.accountType,
        balance: MathExpressionParser.round2(b.totalIncome - b.totalExpense),
        totalIncome: b.totalIncome,
        totalExpense: b.totalExpense,
        transactions: List.unmodifiable(b.transactions),
      );
    }).toList();

    summaries.sort((a, b) {
      final aHasTx = a.transactions.isNotEmpty ? 1 : 0;
      final bHasTx = b.transactions.isNotEmpty ? 1 : 0;
      if (aHasTx != bHasTx) return bHasTx.compareTo(aHasTx);
      final balCmp = b.balance.compareTo(a.balance);
      if (balCmp != 0) return balCmp;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });

    return summaries;
  }
}

class _WalletAccumulator {
  final String name;
  final String accountType;
  double totalIncome = 0.0;
  double totalExpense = 0.0;
  final List<TransactionRecord> transactions = [];

  _WalletAccumulator({
    required this.name,
    required this.accountType,
  });
}

Widget _buildWalletIconBadge(String name, String accountType) {
  if (malaysianBankLogos.containsKey(name) ||
      accountType == 'Bank' ||
      accountType == 'E-Wallet') {
    return buildBankLogoBadge(name);
  }
  return Container(
    width: 34,
    height: 24,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: AppColors.secondary.withValues(alpha: 0.14),
      borderRadius: BorderRadius.circular(6),
    ),
    child: const Icon(
      Icons.payments_outlined,
      size: 14,
      color: AppColors.secondary,
    ),
  );
}

/// Interactive breakdown of Total Available Balance across Banks, E-Wallets,
/// and Cash, plus a separate Assets section displaying Investing balance.
class WalletsAssetsScreen extends StatefulWidget {
  const WalletsAssetsScreen({super.key});

  @override
  State<WalletsAssetsScreen> createState() => _WalletsAssetsScreenState();
}

class _WalletsAssetsScreenState extends State<WalletsAssetsScreen> {
  final NumberFormat _rmFmt =
      NumberFormat.currency(symbol: 'RM ', decimalDigits: 2);
  List<SavedWalletAccount> _customWallets = const [];
  String _loadedForUserId = '';

  String _prefsKey(String uid) =>
      'finwise_saved_wallets_v1_${uid.isEmpty ? 'guest' : uid.toLowerCase()}';

  AuthService? _maybeReadAuth() {
    try {
      return Provider.of<AuthService>(context, listen: false);
    } catch (_) {
      return null;
    }
  }

  FinWiseExtensionsProvider? _maybeWatchExt() {
    try {
      return Provider.of<FinWiseExtensionsProvider>(context);
    } catch (_) {
      return null;
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadSavedWallets();
    });
  }

  Future<void> _loadSavedWallets() async {
    final uid = _maybeReadAuth()?.currentUser?.id ?? '';
    _loadedForUserId = uid;
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_prefsKey(uid));
      if (raw == null || raw.isEmpty) return;
      final decoded = jsonDecode(raw);
      if (decoded is List && mounted) {
        setState(() {
          _customWallets = decoded
              .whereType<Map>()
              .map((m) => SavedWalletAccount.fromJson(Map<String, dynamic>.from(m)))
              .where((w) => w.name.isNotEmpty)
              .toList();
        });
      }
    } catch (_) {}
  }

  Future<void> _pinWallet(String accountType, String accountName) async {
    final cleanName = accountName.trim();
    if (cleanName.isEmpty) return;
    final exists = _customWallets
        .any((w) => w.name.toLowerCase() == cleanName.toLowerCase());
    if (!exists) {
      final updated = [
        ..._customWallets,
        SavedWalletAccount(name: cleanName, accountType: accountType),
      ];
      setState(() => _customWallets = updated);
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(
          _prefsKey(_loadedForUserId),
          jsonEncode(updated.map((w) => w.toJson()).toList()),
        );
      } catch (_) {}
    }
    if (!mounted) return;
    AppToast.show(context, '$cleanName added to Wallets');
  }

  void _openAddWalletSheet() {
    showAccountPickerSheet(
      context,
      onSelected: (type, name) => _pinWallet(type, name),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final txProvider = Provider.of<TransactionProvider>(context);
    final ext = _maybeWatchExt();

    final wallets = WalletBalanceCalculator.computeLiquidWallets(
      transactions: txProvider.transactions,
      ext: ext,
      customWallets: _customWallets,
    );

    final totalLiquidBalance = MathExpressionParser.round2(
      wallets.fold<double>(0.0, (sum, w) => sum + w.balance),
    );
    final totalInflow = MathExpressionParser.round2(
      wallets.fold<double>(0.0, (sum, w) => sum + w.totalIncome),
    );
    final totalOutflow = MathExpressionParser.round2(
      wallets.fold<double>(0.0, (sum, w) => sum + w.totalExpense),
    );

    final portfolio = ext?.computePortfolioSummary();
    final investingValue = portfolio?.totalValueMyr ?? 0.0;
    final investingCost = portfolio?.totalCostMyr ?? 0.0;
    final investingPnl = portfolio?.totalPnlMyr ?? 0.0;
    final investingPnlPct = portfolio?.totalPnlPct ?? 0.0;
    final holdingsCount = ext?.holdings.length ?? 0;
    final combinedNetWorth =
        MathExpressionParser.round2(totalLiquidBalance + investingValue);

    final cardBg = isDark ? AppColors.darkCard : AppColors.surfaceContainerLowest;
    final cardBorder = isDark ? AppColors.darkBorder : AppColors.borderNeutral;
    final titleColor = isDark ? AppColors.darkTextPrimary : AppColors.onSurface;
    final mutedColor = isDark ? AppColors.darkTextMuted : AppColors.textMuted;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Wallets & Assets',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton.icon(
            key: const Key('add_wallet_appbar_button'),
            onPressed: _openAddWalletSheet,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add Wallet'),
          ),
        ],
      ),
      body: SafeArea(
        child: ResponsivePageContainer(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
              // Liquid Balance Hero Card
              Container(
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
                        const Text(
                          'TOTAL AVAILABLE BALANCE',
                          style: TextStyle(
                            fontSize: 11,
                            letterSpacing: 0.7,
                            color: AppColors.primaryFixedDim,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${wallets.length} Wallet${wallets.length == 1 ? '' : 's'}',
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        _rmFmt.format(totalLiquidBalance),
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Banks, E-Wallets & Cash · Investing tracked separately under Assets',
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFFBFDBFE),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _HeroStatPill(
                            icon: Icons.arrow_downward_rounded,
                            iconColor: AppColors.secondaryFixed,
                            label: 'Inflow',
                            value: _rmFmt.format(totalInflow),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _HeroStatPill(
                            icon: Icons.arrow_upward_rounded,
                            iconColor: AppColors.alertCoral,
                            label: 'Outflow',
                            value: _rmFmt.format(totalOutflow),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Section 1: Liquid Banks & Wallets
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Banks & Wallets',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: titleColor,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: _openAddWalletSheet,
                    icon: const Icon(Icons.add_circle_outline, size: 16),
                    label: const Text(
                      'Add Bank / Wallet',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              if (wallets.isEmpty)
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: cardBg,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: cardBorder),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.account_balance_wallet_outlined,
                        size: 36,
                        color: mutedColor,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'No bank or wallet balances yet',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Quick-add your main banks & wallets to track each balance separately:',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: mutedColor),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          for (final preset in const [
                            ('Bank', 'Maybank'),
                            ('Bank', 'RHB Bank'),
                            ('E-Wallet', 'Wise'),
                            ('E-Wallet', "Touch 'n Go eWallet"),
                            ('Cash', 'Cash'),
                          ])
                            ActionChip(
                              label: Text(preset.$2, style: const TextStyle(fontSize: 12)),
                              onPressed: () => _pinWallet(preset.$1, preset.$2),
                            ),
                        ],
                      ),
                    ],
                  ),
                )
              else
                ...wallets.map((w) {
                  final balColor = w.balance >= 0
                      ? (isDark ? AppColors.secondaryFixed : AppColors.secondary)
                      : AppColors.alertCoral;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Material(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        key: Key('wallet_card_${w.name}'),
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => WalletDetailScreen(
                                walletName: w.name,
                                accountType: w.accountType,
                              ),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: cardBorder),
                          ),
                          child: Row(
                            children: [
                              _buildWalletIconBadge(w.name, w.accountType),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      w.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                        color: titleColor,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 1.5,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.primary
                                                .withValues(alpha: 0.1),
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            w.accountType,
                                            style: const TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.primary,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          '${w.transactions.length} tx',
                                          style: TextStyle(
                                            fontSize: 11.5,
                                            color: mutedColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    _rmFmt.format(w.balance),
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: balColor,
                                      fontFeatures: const [
                                        FontFeature.tabularFigures(),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    'Available',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: mutedColor,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 4),
                              Icon(Icons.chevron_right_rounded, color: mutedColor),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),

              const SizedBox(height: 18),

              // Section 2: Assets (Separate from Total Available Balance)
              Row(
                children: [
                  Text(
                    'Assets',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF78350F).withValues(alpha: 0.4)
                          : const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'Excluded from Total Balance',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFD97706),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Material(
                color: cardBg,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  key: const Key('investing_asset_card'),
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => Navigator.of(context).pushNamed('/investing'),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: AppColors.secondary.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                color: AppColors.secondary.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.candlestick_chart_outlined,
                                color: AppColors.secondary,
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Investing Balance',
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w800,
                                      color: titleColor,
                                    ),
                                  ),
                                  Text(
                                    holdingsCount > 0
                                        ? '$holdingsCount holding${holdingsCount == 1 ? '' : 's'} · 7:00 PM MYT EOD Sync'
                                        : 'No holdings yet · Tap to add stocks',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: mutedColor,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  _rmFmt.format(investingValue),
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: titleColor,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                                Text(
                                  '${investingPnl >= 0 ? '+' : ''}${_rmFmt.format(investingPnl)} (${investingPnlPct.toStringAsFixed(2)}%)',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    color: investingPnl >= 0
                                        ? AppColors.secondary
                                        : AppColors.alertCoral,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 4),
                            Icon(Icons.chevron_right_rounded, color: mutedColor),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Divider(height: 1, color: cardBorder),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Cost Basis: ${_rmFmt.format(investingCost)}',
                              style: TextStyle(fontSize: 11.5, color: mutedColor),
                            ),
                            const Text(
                              'Open Investing →',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Subtle Combined Net Worth Summary
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkCard
                      : AppColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: cardBorder),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Combined Net Worth (Liquid + Assets)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: mutedColor,
                        ),
                      ),
                    ),
                    Text(
                      _rmFmt.format(combinedNetWorth),
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w800,
                        color: titleColor,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroStatPill extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  const _HeroStatPill({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(icon, size: 15, color: iconColor),
          const SizedBox(width: 6),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppColors.primaryFixedDim,
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Wallet-scoped transaction ledger letting users view & record transactions
/// directly inside a specific bank/e-wallet (synced automatically with Home).
class WalletDetailScreen extends StatelessWidget {
  final String walletName;
  final String accountType;

  const WalletDetailScreen({
    super.key,
    required this.walletName,
    required this.accountType,
  });

  FinWiseExtensionsProvider? _maybeWatchExt(BuildContext context) {
    try {
      return Provider.of<FinWiseExtensionsProvider>(context);
    } catch (_) {
      return null;
    }
  }

  void _openRecordTransaction(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AddTransactionScreen(
          initialAccountType: accountType,
          initialAccountName: walletName,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final rmFmt = NumberFormat.currency(symbol: 'RM ', decimalDigits: 2);
    final txProvider = Provider.of<TransactionProvider>(context);
    final ext = _maybeWatchExt(context);

    final wallets = WalletBalanceCalculator.computeLiquidWallets(
      transactions: txProvider.transactions,
      ext: ext,
      customWallets: [
        SavedWalletAccount(name: walletName, accountType: accountType),
      ],
    );
    final summary = wallets.firstWhere(
      (w) => w.name.toLowerCase() == walletName.toLowerCase(),
      orElse: () => WalletAccountSummary(
        name: walletName,
        accountType: accountType,
        balance: 0.0,
        totalIncome: 0.0,
        totalExpense: 0.0,
        transactions: const [],
      ),
    );

    final titleColor = isDark ? AppColors.darkTextPrimary : AppColors.onSurface;
    final mutedColor = isDark ? AppColors.darkTextMuted : AppColors.textMuted;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            _buildWalletIconBadge(walletName, accountType),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                walletName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openRecordTransaction(context),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Record'),
      ),
      body: SafeArea(
        child: ResponsivePageContainer(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 92),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
              // Wallet Hero Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppTheme.cardPadding),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.primary, AppColors.primaryContainer],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(AppTheme.cardBorderRadius),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '$accountType · Available Balance'.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 10.5,
                            letterSpacing: 0.6,
                            color: AppColors.primaryFixedDim,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${summary.transactions.length} tx',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.white70,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        rmFmt.format(summary.balance),
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          fontFeatures: [FontFeature.tabularFigures()],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _HeroStatPill(
                            icon: Icons.arrow_downward_rounded,
                            iconColor: AppColors.secondaryFixed,
                            label: 'Inflow',
                            value: rmFmt.format(summary.totalIncome),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _HeroStatPill(
                            icon: Icons.arrow_upward_rounded,
                            iconColor: AppColors.alertCoral,
                            label: 'Outflow',
                            value: rmFmt.format(summary.totalExpense),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        key: const Key('record_in_wallet_button'),
                        onPressed: () => _openRecordTransaction(context),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primary,
                        ),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: Text(
                          'Record in $walletName',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Transactions',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: titleColor,
                ),
              ),
              const SizedBox(height: 8),
              if (summary.transactions.isEmpty)
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkCard
                        : AppColors.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color:
                          isDark ? AppColors.darkBorder : AppColors.borderNeutral,
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        Icons.receipt_long_outlined,
                        size: 36,
                        color: mutedColor,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'No transactions recorded in $walletName yet',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Anything recorded here automatically updates Home & Total Balance.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12, color: mutedColor),
                      ),
                    ],
                  ),
                )
              else
                ...summary.transactions.map((tx) {
                  final trip = ext?.getTripForTx(tx.id);
                  final net = ext?.computeTxNetSummary(tx);
                  final hasPb = net != null && net.receivedTotal > 0;
                  final isEq = net?.record?.isEqual == true;
                  final hasSplit = tx.isExpense &&
                      net != null &&
                      (hasPb || isEq || net.pendingFromOthers > 0.001);
                  final paybackBadge = hasPb
                      ? 'Back ${rmFmt.format(net.receivedTotal)}'
                      : (isEq
                          ? '÷${net!.record!.peopleCount} · ${rmFmt.format(net.equalShare)}/ea'
                          : null);

                  return TransactionCard(
                    transaction: tx,
                    displayAmount:
                        (tx.isExpense && net != null) ? net.netAmount : null,
                    grossPaidAmount: hasSplit ? tx.amount : null,
                    tripName: trip?.name,
                    paybackBadgeText: paybackBadge,
                    onEdit: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              AddTransactionScreen(existingTransaction: tx),
                        ),
                      );
                    },
                    onDelete: () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Delete Transaction'),
                          content: Text('Delete "${tx.title}"?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(ctx).pop(false),
                              child: const Text('Cancel'),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.of(ctx).pop(true),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.alertCoral,
                              ),
                              child: const Text('Delete'),
                            ),
                          ],
                        ),
                      );
                      if (confirmed == true) {
                        await txProvider.deleteTransaction(tx.id);
                      }
                    },
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
