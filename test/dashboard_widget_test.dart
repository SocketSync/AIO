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
      await AuthService().signOut();
      final txProvider = TransactionProvider();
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

      await tester.pumpWidget(_buildTestDashboard(txProvider: txProvider));
      await tester.pumpAndSettle();

      expect(find.text('Total Net Balance'), findsOneWidget);
      expect(find.text('RM 4,000.00'), findsOneWidget);
      expect(find.text('RM 4,200.00'), findsOneWidget);
      expect(find.text('RM 200.00'), findsOneWidget);
      expect(find.text('Quick Services'), findsOneWidget);
      expect(find.text('Budgeting'), findsOneWidget);
      expect(find.text('Savings Goals'), findsOneWidget);
      expect(find.text('AI Insights'), findsOneWidget);
    });
  });
}
