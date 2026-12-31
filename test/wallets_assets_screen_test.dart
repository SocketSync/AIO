import 'package:finwise_app/models/finwise_extensions_models.dart';
import 'package:finwise_app/models/transaction_record.dart';
import 'package:finwise_app/providers/finwise_extensions_provider.dart';
import 'package:finwise_app/providers/savings_goal_provider.dart';
import 'package:finwise_app/providers/theme_provider.dart';
import 'package:finwise_app/providers/transaction_provider.dart';
import 'package:finwise_app/screens/dashboard_screen.dart';
import 'package:finwise_app/screens/wallets_assets_screen.dart';
import 'package:finwise_app/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SeededTransactionProvider extends TransactionProvider {
  final List<TransactionRecord> _seed;
  _SeededTransactionProvider(this._seed);

  @override
  List<TransactionRecord> get transactions => List.unmodifiable(_seed);

  @override
  Future<void> fetchTransactions(String userId) async {}
}

class _SeededExtensionsProvider extends FinWiseExtensionsProvider {
  final List<InvestmentHolding> _seededHoldings;
  _SeededExtensionsProvider(this._seededHoldings);

  @override
  List<InvestmentHolding> get holdings => List.unmodifiable(_seededHoldings);

  @override
  Future<void> loadForUser(String userId) async {}

  @override
  PortfolioSummary computePortfolioSummary() {
    final total = _seededHoldings.fold<double>(
      0.0,
      (sum, h) => sum + (h.quantity * (h.lastClosePrice ?? h.avgCost)),
    );
    final cost = _seededHoldings.fold<double>(
      0.0,
      (sum, h) => sum + (h.quantity * h.avgCost),
    );
    final pnl = total - cost;
    return PortfolioSummary(
      usdMyr: 4.45,
      totalValueMyr: total,
      totalCostMyr: cost,
      totalPnlMyr: pnl,
      totalPnlPct: cost > 0 ? (pnl / cost) * 100 : 0,
      totalDayChangeMyr: 0,
      totalDayChangePct: 0,
    );
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  List<TransactionRecord> sampleTransactions() {
    final now = DateTime.now();
    return [
      TransactionRecord(
        id: 'tx_1',
        userId: 'u1',
        title: 'Salary',
        amount: 3000,
        type: TransactionType.income,
        categoryId: 'salary',
        accountType: 'Bank',
        accountName: 'Maybank',
        date: now,
      ),
      TransactionRecord(
        id: 'tx_2',
        userId: 'u1',
        title: 'Lunch',
        amount: 50,
        type: TransactionType.expense,
        categoryId: 'food_dining',
        accountType: 'Bank',
        accountName: 'Maybank',
        date: now,
      ),
      TransactionRecord(
        id: 'tx_3',
        userId: 'u1',
        title: 'Bonus',
        amount: 1000,
        type: TransactionType.income,
        categoryId: 'salary',
        accountType: 'Bank',
        accountName: 'RHB Bank',
        date: now,
      ),
      TransactionRecord(
        id: 'tx_4',
        userId: 'u1',
        title: 'Wise Top-up',
        amount: 500,
        type: TransactionType.income,
        categoryId: 'other',
        accountType: 'E-Wallet',
        accountName: 'Wise',
        date: now,
      ),
      TransactionRecord(
        id: 'tx_5',
        userId: 'u1',
        title: 'Moomoo Buy',
        amount: 2000,
        type: TransactionType.expense,
        categoryId: 'investments',
        accountType: 'Investment',
        accountName: 'Moomoo',
        date: now,
      ),
    ];
  }

  test('WalletBalanceCalculator splits liquid wallets and excludes Investing', () {
    final wallets = WalletBalanceCalculator.computeLiquidWallets(
      transactions: sampleTransactions(),
      customWallets: const [
        SavedWalletAccount(name: 'Cash', accountType: 'Cash'),
      ],
    );

    final byName = {for (final w in wallets) w.name: w};
    expect(byName.containsKey('Moomoo'), isFalse);
    expect(byName['Maybank']!.balance, 2950.0);
    expect(byName['Maybank']!.transactions.length, 2);
    expect(byName['RHB Bank']!.balance, 1000.0);
    expect(byName['Wise']!.balance, 500.0);
    expect(byName['Cash']!.balance, 0.0);
    expect(byName['Cash']!.transactions, isEmpty);

    final totalLiquid = wallets.fold<double>(0.0, (s, w) => s + w.balance);
    expect(totalLiquid, 4450.0);
  });

  testWidgets('WalletsAssetsScreen separates Investing under Assets and opens WalletDetailScreen', (tester) async {
    final txP = _SeededTransactionProvider(sampleTransactions());
    final extP = _SeededExtensionsProvider([
      InvestmentHolding(
        id: 'h1',
        market: 'MY',
        symbol: '1155.KL',
        name: 'Maybank',
        quantity: 100,
        avgCost: 9.0,
        lastClosePrice: 10.5,
        currency: 'MYR',
        platform: 'Moomoo',
      ),
    ]);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthService>.value(value: AuthService()),
          ChangeNotifierProvider<TransactionProvider>.value(value: txP),
          ChangeNotifierProvider<FinWiseExtensionsProvider>.value(value: extP),
        ],
        child: const MaterialApp(
          home: WalletsAssetsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Liquid total is 4,450.00 (excludes 1,050.00 Investing balance!)
    expect(find.text('RM 4,450.00'), findsOneWidget);
    expect(find.byKey(const Key('wallet_card_Maybank')), findsOneWidget);
    expect(find.byKey(const Key('wallet_card_RHB Bank')), findsOneWidget);
    expect(find.byKey(const Key('wallet_card_Wise')), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(const Key('investing_asset_card')),
      200,
    );
    expect(find.text('Excluded from Total Balance'), findsOneWidget);
    expect(find.text('Investing Balance'), findsOneWidget);
    expect(find.text('RM 1,050.00'), findsOneWidget);

    // Tap Maybank wallet to open scoped WalletDetailScreen
    await tester.scrollUntilVisible(
      find.byKey(const Key('wallet_card_Maybank')),
      -200,
    );
    await tester.tap(find.byKey(const Key('wallet_card_Maybank')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('record_in_wallet_button')), findsOneWidget);
    expect(find.text('Record in Maybank'), findsOneWidget);
    expect(find.text('Salary'), findsWidgets);
    expect(find.text('Lunch'), findsOneWidget);
    expect(find.text('Bonus'), findsNothing);
    expect(find.text('Wise Top-up'), findsNothing);
  });

  testWidgets('Tapping Total Available Balance card on Dashboard navigates to /wallets', (tester) async {
    final txP = _SeededTransactionProvider(sampleTransactions());
    final goalP = SavingsGoalProvider();
    final extP = _SeededExtensionsProvider(const []);
    final themeP = ThemeProvider();
    final auth = AuthService();

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<AuthService>.value(value: auth),
          ChangeNotifierProvider<TransactionProvider>.value(value: txP),
          ChangeNotifierProvider<SavingsGoalProvider>.value(value: goalP),
          ChangeNotifierProvider<FinWiseExtensionsProvider>.value(value: extP),
          ChangeNotifierProvider<ThemeProvider>.value(value: themeP),
        ],
        child: MaterialApp(
          home: const DashboardScreen(),
          routes: {
            '/wallets': (_) => const WalletsAssetsScreen(),
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Wallets & Assets'), findsOneWidget);
    await tester.tap(find.byKey(const Key('total_balance_card_tap')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('wallet_card_Maybank')), findsOneWidget);
    expect(find.byKey(const Key('investing_asset_card')), findsOneWidget);
  });
}
