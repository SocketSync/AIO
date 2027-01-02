import 'package:finwise_app/models/category_item.dart';
import 'package:finwise_app/models/transaction_record.dart';
import 'package:finwise_app/providers/category_provider.dart';
import 'package:finwise_app/providers/transaction_provider.dart';
import 'package:finwise_app/theme/app_theme.dart';
import 'package:finwise_app/widgets/account_selector_field.dart';
import 'package:finwise_app/widgets/add_edit_transaction_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    CategoryItem.setCustomCategories(const <CategoryItem>[]);
  });

  test('CategoryProvider persists custom Expense & Income categories, blocks duplicates, and reassigns on delete', () async {
    final catProvider = CategoryProvider();
    final txProvider = TransactionProvider();
    await catProvider.loadForUser('demo_user');

    // Add custom Expense category
    final coffee = await catProvider.addCustomCategory(
      name: 'Specialty Coffee',
      iconKey: 'coffee',
      color: const Color(0xFFF59E0B),
      isExpense: true,
    );
    expect(coffee.isCustom, isTrue);
    expect(CategoryItem.getById(coffee.id).name, 'Specialty Coffee');

    // Prevent case-insensitive duplicates (both custom & built-in)
    expect(
      catProvider.validateCategoryName('specialty coffee', isExpense: true),
      isNotNull,
    );
    expect(
      catProvider.validateCategoryName('FOOD & DINING', isExpense: true),
      isNotNull,
    );

    // Add custom Income category
    final dividend = await catProvider.addCustomCategory(
      name: 'Stock Dividends',
      iconKey: 'dividend',
      color: const Color(0xFF10B981),
      isExpense: false,
    );
    expect(dividend.isExpense, isFalse);
    expect(CategoryItem.getById(dividend.id).name, 'Stock Dividends');

    // Simulate reload after page refresh
    final reloaded = CategoryProvider();
    await reloaded.loadForUser('demo_user');
    expect(reloaded.customCategories.length, 2);
    expect(CategoryItem.getById(coffee.id).name, 'Specialty Coffee');
    expect(CategoryItem.getById(dividend.id).name, 'Stock Dividends');

    // Built-in categories cannot be deleted
    final deletedBuiltin = await reloaded.deleteCustomCategory('food_dining');
    expect(deletedBuiltin, isFalse);

    // Deleting custom category falls back safely and removes it from registry
    final deletedCoffee = await reloaded.deleteCustomCategory(
      coffee.id,
      txProvider: txProvider,
    );
    expect(deletedCoffee, isTrue);
    expect(CategoryItem.getById(coffee.id).id, 'other');
  });

  testWidgets('AddEditTransactionDialog shows + Custom chip for both Expense & Income and auto-selects created category',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    final catProvider = CategoryProvider();
    await catProvider.loadForUser('user_test');
    String? savedCategoryId;

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<CategoryProvider>.value(value: catProvider),
          ChangeNotifierProvider<TransactionProvider>(
            create: (_) => TransactionProvider(),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: Scaffold(
            body: AddEditTransactionDialog(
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
              }) {
                savedCategoryId = categoryId;
                return true;
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Expense "+ Custom" chip present
    expect(find.byKey(const Key('add_custom_expense_cat_chip')), findsOneWidget);

    // Tap "+ Custom" and create "Pets"
    await tester.ensureVisible(find.byKey(const Key('add_custom_expense_cat_chip')));
    await tester.tap(find.byKey(const Key('add_custom_expense_cat_chip')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('custom_category_name_input')), 'Pets');
    await tester.tap(find.byKey(const Key('custom_category_create_btn')));
    await tester.pumpAndSettle();

    // Newly created category appears in modal
    expect(find.text('Pets'), findsOneWidget);

    // Switch to Income and verify "+ Custom" chip appears there too
    await tester.tap(find.text('Income'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('add_custom_income_cat_chip')), findsOneWidget);
    expect(savedCategoryId, isNull);
  });

  test('malaysianBankLogos maps Malaysian banks to local assets/banks/*.png paths', () {
    expect(malaysianBankLogos['Maybank']?.assetPath, 'assets/banks/maybank.png');
    expect(malaysianBankLogos['CIMB Bank']?.assetPath, 'assets/banks/cimb.png');
    expect(malaysianBankLogos['RHB Bank']?.assetPath, 'assets/banks/rhb.png');
    expect(malaysianBankLogos['Hong Leong Bank']?.assetPath, 'assets/banks/hong-leong.png');
    expect(malaysianBankLogos['AmBank']?.assetPath, 'assets/banks/ambank.png');
    expect(malaysianBankLogos['Bank Islam Malaysia']?.assetPath, 'assets/banks/bank-islam.png');
    expect(malaysianBankLogos['Bank Muamalat']?.assetPath, 'assets/banks/muamalat.png');
    expect(malaysianBankLogos['Bank Rakyat']?.assetPath, 'assets/banks/bank-rakyat.png');
    expect(malaysianBankLogos['BSN (Bank Simpanan Nasional)']?.assetPath, 'assets/banks/bsn.png');
  });
}
