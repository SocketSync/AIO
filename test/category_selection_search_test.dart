import 'package:finwise_app/models/category_item.dart';
import 'package:finwise_app/models/transaction_record.dart';
import 'package:finwise_app/providers/transaction_provider.dart';
import 'package:finwise_app/screens/add_transaction_screen.dart';
import 'package:finwise_app/widgets/add_edit_transaction_dialog.dart';
import 'package:finwise_app/widgets/searchable_category_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  group('AIO-162: SearchableCategorySelector & transaction form integration', () {
    testWidgets('filters categories case-insensitively, handles empty state, and clears search',
        (WidgetTester tester) async {
      String selected = 'food_dining';

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: StatefulBuilder(
              builder: (context, setState) => SearchableCategorySelector(
                categories: CategoryItem.defaultCategories
                    .where((c) => c.isExpense)
                    .toList(),
                selectedCategoryId: selected,
                onSelected: (id) => setState(() => selected = id),
              ),
            ),
          ),
        ),
      );

      expect(find.byKey(const Key('category_search_field')), findsOneWidget);
      expect(find.text('Food & Dining'), findsOneWidget);
      expect(find.text('Transportation'), findsOneWidget);

      await tester.enterText(
          find.byKey(const Key('category_search_field')), 'trans');
      await tester.pumpAndSettle();

      expect(find.text('Transportation'), findsOneWidget);
      expect(find.text('Food & Dining'), findsNothing);

      await tester.tap(find.text('Transportation'));
      await tester.pumpAndSettle();
      expect(selected, 'transportation');

      await tester.enterText(
          find.byKey(const Key('category_search_field')), 'nonexistent');
      await tester.pumpAndSettle();

      expect(
        find.text('No matching categories for "nonexistent"'),
        findsOneWidget,
      );

      await tester.tap(find.text('Clear search'));
      await tester.pumpAndSettle();
      expect(find.text('Food & Dining'), findsOneWidget);
      expect(find.text('Groceries'), findsOneWidget);
    });

    testWidgets('AddTransactionScreen and AddEditTransactionDialog expose category search',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      final provider = TransactionProvider();
      addTearDown(provider.dispose);

      await tester.pumpWidget(
        ChangeNotifierProvider<TransactionProvider>.value(
          value: provider,
          child: const MaterialApp(home: AddTransactionScreen()),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('category_search_field')));
      await tester.enterText(
          find.byKey(const Key('category_search_field')), 'grocer');
      await tester.pumpAndSettle();
      expect(find.text('Groceries'), findsOneWidget);
      expect(find.text('Entertainment'), findsNothing);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AddEditTransactionDialog(
              transactionToEdit: TransactionRecord(
                id: 'tx-1',
                userId: 'u-1',
                title: 'Coffee',
                amount: 12.0,
                type: TransactionType.expense,
                categoryId: 'food_dining',
                date: DateTime(2026, 6, 1),
              ),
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
              }) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.byKey(const Key('category_search_field')));
      await tester.enterText(
          find.byKey(const Key('category_search_field')), 'health');
      await tester.pumpAndSettle();
      expect(find.text('Health & Wellness'), findsOneWidget);
      expect(find.text('Food & Dining'), findsNothing);
    });
  });
}
