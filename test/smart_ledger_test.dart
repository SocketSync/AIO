import 'package:finwise_app/models/smart_ledger_models.dart';
import 'package:finwise_app/models/transaction_record.dart';
import 'package:finwise_app/providers/smart_ledger_provider.dart';
import 'package:finwise_app/providers/transaction_provider.dart';
import 'package:finwise_app/screens/smart_ledger_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

TransactionRecord _tx({
  required String id,
  required String title,
  required double amount,
  required DateTime date,
  TransactionType type = TransactionType.expense,
  String accountName = 'Cash',
}) {
  return TransactionRecord(
    id: id,
    userId: 'u1',
    title: title,
    amount: amount,
    type: type,
    categoryId: type == TransactionType.income ? 'salary' : 'other',
    accountName: accountName,
    date: date,
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('SmartLedgerCalculator', () {
    test('pulls flight bought in Jan out of Jan daily expense while summing Jan+Feb in Trip total', () {
      final txs = [
        _tx(id: 'flight', title: 'AirAsia Flight', amount: 600, date: DateTime(2027, 1, 10)),
        _tx(id: 'lunch', title: 'Lunch', amount: 20, date: DateTime(2027, 1, 11)),
        _tx(id: 'hotel', title: 'Hotel Stay', amount: 400, date: DateTime(2027, 2, 12)),
      ];
      final trip = SmartTrip(
        id: 'trip-1',
        name: 'Feb Trip',
        excludeFromMonthlyBudget: true,
        transactionIds: ['flight', 'hotel'],
        createdAt: DateTime(2027, 1, 10),
      );

      final janSummary = SmartLedgerCalculator.computeAdjustedMonthlyExpense(
        transactions: txs,
        month: DateTime(2027, 1, 1),
        trips: [trip],
        offsets: const [],
        excludeTrips: true,
      );

      expect(janSummary.rawExpense, 620.0);
      expect(janSummary.tripExcludedAmount, 600.0);
      expect(janSummary.adjustedPersonalExpense, 20.0);
      expect(janSummary.tripTotalSpend['trip-1'], 1000.0);
    });

    test('computes linked reimbursement 40 - (15 + 14) = 11 net personal expense', () {
      final txs = [
        _tx(id: 'grp-1', title: 'Group Dinner', amount: 40, date: DateTime(2027, 1, 5), accountName: 'TNG eWallet'),
      ];
      final offset = ReimbursementOffset(
        id: 'off-1',
        transactionId: 'grp-1',
        transactionTitle: 'Group Dinner',
        paidAmount: 40,
        expectedRecovery: 30,
        entries: [
          ReimbursementEntry(
            id: 'e1',
            payerName: 'Aiman',
            amount: 15,
            date: DateTime(2027, 1, 6),
            accountName: 'TNG eWallet',
          ),
          ReimbursementEntry(
            id: 'e2',
            payerName: 'Mei',
            amount: 14,
            date: DateTime(2027, 1, 6),
            accountName: 'TNG eWallet',
          ),
        ],
        createdAt: DateTime(2027, 1, 5),
      );

      expect(offset.totalRecovered, 29.0);
      expect(offset.netPersonalExpense, 11.0);
      expect(offset.pendingRecovery, 1.0);
      expect(offset.isSettled, isFalse);

      final summary = SmartLedgerCalculator.computeAdjustedMonthlyExpense(
        transactions: txs,
        month: DateTime(2027, 1, 1),
        trips: const [],
        offsets: [offset],
      );
      expect(summary.rawExpense, 40.0);
      expect(summary.reimbursementRecoveredAmount, 29.0);
      expect(summary.adjustedPersonalExpense, 11.0);
    });

    test('transfers MAE -> TNG RM 100 without changing income/expense and tracks payback inflow', () {
      final txs = [
        _tx(id: 'd1', title: 'Dinner', amount: 40, date: DateTime(2027, 1, 5), accountName: 'TNG eWallet'),
      ];
      final transfers = [
        AccountTransfer(
          id: 'tr-1',
          fromAccount: 'MAE',
          toAccount: 'TNG eWallet',
          amount: 100,
          date: DateTime(2027, 1, 5),
        ),
      ];
      final offsets = [
        ReimbursementOffset(
          id: 'off-1',
          transactionId: 'd1',
          transactionTitle: 'Dinner',
          paidAmount: 40,
          expectedRecovery: 29,
          entries: [
            ReimbursementEntry(
              id: 'e1',
              payerName: 'Friend',
              amount: 29,
              date: DateTime(2027, 1, 6),
              accountName: 'TNG eWallet',
            ),
          ],
          createdAt: DateTime(2027, 1, 5),
        ),
      ];

      final balances = SmartLedgerCalculator.computeAccountBalances(
        transactions: txs,
        transfers: transfers,
        offsets: offsets,
        openingBalances: {'MAE': 500, 'TNG eWallet': 10},
      );
      final byName = {for (final b in balances) b.accountName: b};

      expect(byName['MAE']!.computedBalance, 400.0);
      // 10 + 100 (transfer in) - 40 (expense) + 29 (reimbursement) = 99
      expect(byName['TNG eWallet']!.computedBalance, 99.0);
    });

    test('detects unsettled reimbursement clue during reconciliation', () {
      final result = SmartLedgerCalculator.detectReconciliationClues(
        accountName: 'TNG eWallet',
        ledgerBalance: 70,
        actualBalance: 99,
        transactions: const [],
        transfers: const [],
        offsets: [
          ReimbursementOffset(
            id: 'off-1',
            transactionTitle: 'Lunch',
            paidAmount: 40,
            expectedRecovery: 29,
            createdAt: DateTime(2027, 1, 5),
          ),
        ],
      );

      expect(result.matched, isFalse);
      expect(result.discrepancy, 29.0);
      expect(result.clues.first.category, 'reimbursement');
      expect(result.clues.first.confidence, 'high');
    });

    test('computes Moomoo portfolio valuation and unrealized P&L in MYR', () {
      final summary = SmartLedgerCalculator.computePortfolioSummary(
        holdings: const [
          InvestmentHolding(
            id: 'h1',
            symbol: 'AAPL',
            name: 'Apple',
            shares: 2,
            avgCost: 200,
            currency: 'USD',
            lastClosePrice: 225,
            previousClosePrice: 220,
          ),
          InvestmentHolding(
            id: 'h2',
            symbol: '1155.KL',
            name: 'Maybank',
            shares: 100,
            avgCost: 10,
            currency: 'MYR',
            lastClosePrice: 10.5,
            previousClosePrice: 10.4,
          ),
        ],
        usdToMyrRate: 4.5,
      );

      // AAPL: 2*225*4.5 = 2025 MYR, Maybank: 100*10.5 = 1050 MYR -> 3075 MYR
      expect(summary.totalMarketValueMyr, 3075.0);
      // Cost: 2*200*4.5 = 1800 MYR + 1000 MYR = 2800 MYR
      expect(summary.totalCostMyr, 2800.0);
      expect(summary.totalUnrealizedPnLMyr, 275.0);
      expect(summary.totalDailyChangeMyr, 55.0);
    });
  });

  group('SmartLedgerScreen widget', () {
    testWidgets('renders all 4 tabs cleanly and switches without errors',
        (tester) async {
      final ledger = SmartLedgerProvider();
      final txProvider = TransactionProvider();
      addTearDown(ledger.dispose);
      addTearDown(txProvider.dispose);

      ledger.addTrip(name: 'Feb Japan Trip');
      ledger.createReimbursementOffset(
        transactionTitle: 'Dinner Group',
        paidAmount: 40,
        expectedRecovery: 29,
      );
      ledger.addReimbursementPayback(
        offsetId: ledger.offsets.first.id,
        payerName: 'Aiman',
        amount: 29,
        accountName: 'TNG eWallet',
      );
      ledger.addOrUpdateHolding(
        symbol: 'AAPL',
        name: 'Apple Inc.',
        shares: 1,
        avgCost: 200,
        currency: 'USD',
      );

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<SmartLedgerProvider>.value(value: ledger),
            ChangeNotifierProvider<TransactionProvider>.value(value: txProvider),
          ],
          child: const MaterialApp(
            home: SmartLedgerScreen(),
          ),
        ),
      );

      expect(find.text('Smart Ledger Hub'), findsOneWidget);
      expect(find.text('Feb Japan Trip'), findsOneWidget);

      await tester.tap(find.text('Paybacks'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Paid RM 40.00 − Recovered RM 29.00 = Net RM 11.00'), findsOneWidget);

      await tester.tap(find.text('Accounts'));
      await tester.pumpAndSettle();
      expect(find.text('TNG eWallet'), findsOneWidget);
      expect(find.text('MAE'), findsOneWidget);

      await tester.tap(find.text('Moomoo'));
      await tester.pumpAndSettle();
      expect(find.textContaining('AAPL'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
