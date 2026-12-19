import 'package:finwise_app/models/transaction_record.dart';
import 'package:finwise_app/providers/profile_provider.dart';
import 'package:finwise_app/providers/savings_goal_provider.dart';
import 'package:finwise_app/providers/transaction_provider.dart';
import 'package:finwise_app/screens/dashboard_screen.dart';
import 'package:finwise_app/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  group('AIO-159: Transaction pagination & lazy loading', () {
    test('TransactionProvider paginates, loads more, and resets on filter changes', () async {
      final provider = TransactionProvider(pageSize: 5);
      addTearDown(provider.dispose);

      for (int i = 1; i <= 12; i++) {
        await provider.addTransaction(
          title: 'Tx Item $i',
          amount: 10.0 * i,
          type: TransactionType.expense,
          categoryId: i.isEven ? 'food_dining' : 'groceries',
          date: DateTime(2026, 6, i),
        );
      }

      expect(provider.filteredTransactions, hasLength(12));
      expect(provider.paginatedTransactions, hasLength(5));
      expect(provider.hasMoreTransactions, isTrue);
      expect(provider.remainingTransactionCount, 7);

      provider.loadMoreTransactions();
      expect(provider.paginatedTransactions, hasLength(10));
      expect(provider.hasMoreTransactions, isTrue);
      expect(provider.remainingTransactionCount, 2);

      provider.loadMoreTransactions();
      expect(provider.paginatedTransactions, hasLength(12));
      expect(provider.hasMoreTransactions, isFalse);
      expect(provider.remainingTransactionCount, 0);

      // Filter change resets visible slice back to pageSize
      provider.setCategoryFilter('food_dining');
      expect(provider.filteredTransactions, hasLength(6));
      expect(provider.paginatedTransactions, hasLength(5));
      expect(provider.hasMoreTransactions, isTrue);
      expect(provider.remainingTransactionCount, 1);

      provider.clearFilters();
      expect(provider.paginatedTransactions, hasLength(5));
    });

    testWidgets('DashboardScreen renders Showing X of Y and loads more on button tap',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(900, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final auth = AuthService();
      final provider = TransactionProvider(pageSize: 3);
      final goals = SavingsGoalProvider();
      final profile = ProfileProvider();
      addTearDown(() {
        provider.dispose();
        goals.dispose();
        profile.dispose();
      });

      await tester.runAsync(() async {
        for (int i = 1; i <= 8; i++) {
          await provider.addTransaction(
            title: 'Paged Item #$i',
            amount: 15.0 + i,
            type: TransactionType.expense,
            categoryId: 'food_dining',
            date: DateTime(2026, 6, i),
          );
        }
      });

      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider<AuthService>.value(value: auth),
            ChangeNotifierProvider<TransactionProvider>.value(value: provider),
            ChangeNotifierProvider<SavingsGoalProvider>.value(value: goals),
            ChangeNotifierProvider<ProfileProvider>.value(value: profile),
          ],
          child: const MaterialApp(home: DashboardScreen()),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.text('Showing 3 of 8 transactions'), findsOneWidget);
      expect(find.text('Load More (5 remaining)'), findsOneWidget);

      // Scrolling down to the Load More button triggers lazy loading or tap loads next page.
      await tester.ensureVisible(find.text('Load More (5 remaining)'));
      await tester.pump(const Duration(milliseconds: 200));

      if (find.text('Load More (2 remaining)').evaluate().isNotEmpty) {
        await tester.ensureVisible(find.text('Load More (2 remaining)'));
        await tester.pump(const Duration(milliseconds: 100));
        if (find.text('Load More (2 remaining)').evaluate().isNotEmpty) {
          await tester.tap(find.text('Load More (2 remaining)'));
          await tester.pump(const Duration(milliseconds: 200));
        }
      }

      expect(find.text('Showing 8 of 8 transactions'), findsOneWidget);
      expect(find.textContaining('Load More'), findsNothing);
    });
  });
}
