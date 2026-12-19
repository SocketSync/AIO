import 'package:finwise_app/models/transaction_record.dart';
import 'package:finwise_app/providers/profile_provider.dart';
import 'package:finwise_app/providers/savings_goal_provider.dart';
import 'package:finwise_app/providers/transaction_provider.dart';
import 'package:finwise_app/screens/dashboard_screen.dart';
import 'package:finwise_app/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

Widget _buildTestDashboard({
  required TransactionProvider txProvider,
}) {
  return MultiProvider(
    providers: [
      ChangeNotifierProvider<AuthService>.value(value: AuthService()),
      ChangeNotifierProvider<ProfileProvider>(create: (_) => ProfileProvider()),
      ChangeNotifierProvider<TransactionProvider>.value(value: txProvider),
      ChangeNotifierProvider<SavingsGoalProvider>(
        create: (_) => SavingsGoalProvider(),
      ),
    ],
    child: const MaterialApp(
      home: DashboardScreen(),
    ),
  );
}

void main() {
  group('AIO-200: DashboardScreen balance card & quick services', () {
    testWidgets('renders Total Net Balance, income/expenses, and quick actions',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final txProvider = TransactionProvider();
      await tester.runAsync(() async {
        await AuthService().signOut();
        await txProvider.addTransaction(
          title: 'Monthly Salary',
          amount: 4200.00,
          type: TransactionType.income,
          categoryId: 'salary',
          date: DateTime(2026, 12, 1),
        );
        await txProvider.addTransaction(
          title: 'Jaya Grocer',
          amount: 200.00,
          type: TransactionType.expense,
          categoryId: 'groceries',
          date: DateTime(2026, 12, 5),
        );
      });

      await tester.pumpWidget(_buildTestDashboard(txProvider: txProvider));
      await tester.pumpAndSettle();

      expect(find.text('Total Net Balance'), findsOneWidget);
      expect(find.text('RM 4,000.00'), findsOneWidget);
      expect(find.text('RM 4,200.00'), findsOneWidget);
      expect(find.text('RM 200.00'), findsAtLeastNWidgets(1));
      expect(find.text('Quick Services'), findsOneWidget);
      expect(find.text('Budgeting'), findsOneWidget);
      expect(find.text('Savings Goals'), findsOneWidget);
      expect(find.text('AI Insights'), findsOneWidget);
    });
  });

  group('AIO-200: DashboardScreen transaction list, filtering, and empty state',
      () {
    testWidgets('displays transaction items and filters via category chips',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final txProvider = TransactionProvider();
      await tester.runAsync(() async {
        await AuthService().signOut();
        await txProvider.addTransaction(
          title: 'ZUS Latte',
          amount: 14.90,
          type: TransactionType.expense,
          categoryId: 'food_dining',
          date: DateTime(2026, 12, 12),
        );
        await txProvider.addTransaction(
          title: 'LRT Pass',
          amount: 50.00,
          type: TransactionType.expense,
          categoryId: 'transport',
          date: DateTime(2026, 12, 13),
        );
      });

      await tester.pumpWidget(_buildTestDashboard(txProvider: txProvider));
      await tester.pumpAndSettle();

      expect(find.text('Recent Transactions'), findsOneWidget);
      expect(find.text('ZUS Latte'), findsOneWidget);
      expect(find.text('LRT Pass'), findsOneWidget);

      await tester.ensureVisible(
        find.widgetWithText(FilterChip, 'Food & Dining'),
      );
      await tester.tap(find.widgetWithText(FilterChip, 'Food & Dining'));
      await tester.pumpAndSettle();

      expect(find.text('ZUS Latte'), findsOneWidget);
      expect(find.text('LRT Pass'), findsNothing);
      expect(find.text('Clear Filter'), findsOneWidget);

      await tester.tap(find.text('Clear Filter'));
      await tester.pumpAndSettle();
      expect(find.text('LRT Pass'), findsOneWidget);
    });

    testWidgets('renders empty state when provider has no transactions',
        (WidgetTester tester) async {
      await tester.runAsync(() async => AuthService().signOut());
      final emptyProvider = TransactionProvider();

      await tester.pumpWidget(_buildTestDashboard(txProvider: emptyProvider));
      await tester.pumpAndSettle();

      expect(find.text('RM 0.00'), findsAtLeastNWidgets(1));
      expect(find.text('No transactions recorded'), findsOneWidget);
      expect(
        find.text(
          'Tap "+ Add Transaction" to record your daily income or expenses.',
        ),
        findsOneWidget,
      );
    });
  });
}
