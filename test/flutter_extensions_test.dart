import 'package:finwise_app/models/finwise_extensions_models.dart';
import 'package:finwise_app/models/transaction_record.dart';
import 'package:finwise_app/providers/finwise_extensions_provider.dart';
import 'package:finwise_app/providers/savings_goal_provider.dart';
import 'package:finwise_app/providers/theme_provider.dart';
import 'package:finwise_app/providers/transaction_provider.dart';
import 'package:finwise_app/screens/add_transaction_screen.dart';
import 'package:finwise_app/screens/dashboard_screen.dart';
import 'package:finwise_app/screens/investing_screen.dart';
import 'package:finwise_app/services/auth_service.dart';
import 'package:finwise_app/utils/math_expression_parser.dart';
import 'package:finwise_app/widgets/transaction_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('MathExpressionParser handles formulas and payback terms safely', () {
    final r1 = MathExpressionParser.evaluate('8*1.16');
    expect(r1.ok, isTrue);
    expect(r1.value, 9.28);
    expect(r1.hasOperator, isTrue);

    final r2 = MathExpressionParser.evaluate('320/8');
    expect(r2.value, 40.0);

    expect(MathExpressionParser.evaluate('10/0').ok, isFalse);
    expect(MathExpressionParser.evaluate('alert(1)').ok, isFalse);

    final pb = MathExpressionParser.parsePaybackEntries('8+12+6');
    expect(pb.ok, isTrue);
    expect(pb.total, 26.0);
    expect(pb.terms.map((t) => t.amount).toList(), [8.0, 12.0, 6.0]);

    final pb2 = MathExpressionParser.parsePaybackEntries('8*1.16+12');
    expect(pb2.ok, isTrue);
    expect(pb2.total, 21.28);
    expect(pb2.terms.first.expr, '8*1.16');
  });

  test('FinWiseExtensionsProvider tracks Trips, Paybacks, Equal Split, and Investing', () {
    final ext = FinWiseExtensionsProvider();
    final japan = ext.createTrip(name: 'Japan27', budget: 4000);
    final txFlight = TransactionRecord(
      id: 't1',
      userId: 'u1',
      title: 'AirAsia Flight',
      amount: 500,
      type: TransactionType.expense,
      categoryId: 'transportation',
      date: DateTime(2026, 11, 20),
    );
    final txDinner = TransactionRecord(
      id: 't2',
      userId: 'u1',
      title: 'Dinner',
      amount: 40,
      type: TransactionType.expense,
      categoryId: 'food_dining',
      date: DateTime(2026, 12, 30),
    );
    ext.linkTxToTrip('t1', japan.id);
    ext.linkTxToTrip('t2', japan.id);
    ext.appendPaybacks('t2', '8+12+6');
    expect(ext.effectiveExpenseAmount(txDinner), 14.0);

    final stats = ext.computeTripStats(japan.id, [txFlight, txDinner]);
    expect(stats.count, 2);
    expect(stats.total, 514.0);
    expect(stats.byMonth.length, 2);

    // Equal split
    ext.saveSplitRecord(
      't3',
      SplitOffsetRecord(mode: 'equal', peopleCount: 8, updatedAt: DateTime.now()),
    );
    final gathering = TransactionRecord(
      id: 't3',
      userId: 'u1',
      title: 'Gathering',
      amount: 320,
      type: TransactionType.expense,
      categoryId: 'food_dining',
      date: DateTime(2026, 12, 30),
    );
    final eqSummary = ext.computeTxNetSummary(gathering);
    expect(eqSummary.equalShare, 40.0);
    expect(eqSummary.pendingFromOthers, 280.0);

    // Investing + Buy More weighted avg
    final mb = ext.addHolding(
      symbol: '1155',
      name: 'Maybank',
      market: 'MY',
      quantity: 500,
      avgCost: 10.0,
    );
    expect(mb.symbol, '1155.KL');
    final updated = ext.buyMoreHolding(mb.id, 500, 10.4);
    expect(updated!.quantity, 1000);
    expect(updated.avgCost, 10.2);

    final slotBefore = getLatestMyt7pmSlot(DateTime.utc(2026, 12, 30, 6));
    expect(slotBefore, '2026-12-29 19:00 MYT');
    final slotAfter = getLatestMyt7pmSlot(DateTime.utc(2026, 12, 30, 11, 5));
    expect(slotAfter, '2026-12-30 19:00 MYT');
  });

  testWidgets('DashboardScreen renders cleanly without RenderFlex overflow and shows Investing & Trip Groups', (tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: AuthService()),
          ChangeNotifierProvider(create: (_) => TransactionProvider()),
          ChangeNotifierProvider(create: (_) => SavingsGoalProvider()),
          ChangeNotifierProvider(create: (_) => FinWiseExtensionsProvider()),
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ],
        child: const MaterialApp(home: DashboardScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Investing'), findsOneWidget);
    expect(find.text('Moomoo · 7PM EOD'), findsOneWidget);
    expect(find.textContaining('Trip Groups'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('AddTransactionScreen places Note above Date and shows calculation hint', (tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => TransactionProvider()),
          ChangeNotifierProvider(create: (_) => FinWiseExtensionsProvider()),
        ],
        child: const MaterialApp(home: AddTransactionScreen()),
      ),
    );
    await tester.pumpAndSettle();
    final noteY = tester.getTopLeft(find.text('Note')).dy;
    final dateY = tester.getTopLeft(find.text('Date')).dy;
    expect(noteY, lessThan(dateY));
    expect(find.textContaining('supports calculation'), findsOneWidget);
    expect(find.text('Split / Payback (Optional)'), findsOneWidget);
  });

  testWidgets('InvestingScreen renders hero summary and Add Stock button', (tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: AuthService()),
          ChangeNotifierProvider(create: (_) => FinWiseExtensionsProvider()),
        ],
        child: const MaterialApp(home: InvestingScreen()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Investing · Moomoo'), findsOneWidget);
    expect(find.text('Add Stock'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('TransactionRecord and TransactionCard strip [[fw_acc:...]] tags and show clean title', (tester) async {
    final tx = TransactionRecord.fromJson({
      'id': 'tx_fw_acc',
      'user_id': 'u1',
      'title': 'Opening Balance',
      'amount': 5230.0,
      'type': 'income',
      'category_id': 'salary',
      'transaction_date': '2026-12-16T00:00:00.000Z',
      'notes': 'Initial test balance\n[[fw_acc:{"id":"acc_bank_hlb","name":"Hong Leong Bank","type":"Bank"}]]',
    });

    expect(tx.notes, 'Initial test balance');
    expect(tx.accountName, 'Hong Leong Bank');
    expect(tx.accountType, 'Bank');
    expect(tx.receiptItems.length, 1);
    expect(tx.receiptItems.first['item_name'], 'Initial test balance');

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TransactionCard(
            transaction: tx,
            onEdit: () {},
            onDelete: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Opening Balance'), findsOneWidget);
    expect(find.textContaining('Description:'), findsNothing);
    expect(find.text('Hong Leong Bank'), findsOneWidget);
    expect(find.textContaining('fw_acc'), findsNothing);
  });
}
