import 'package:finwise_app/models/transaction_record.dart';
import 'package:finwise_app/providers/profile_provider.dart';
import 'package:finwise_app/theme/app_theme.dart';
import 'package:finwise_app/widgets/transaction_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

void main() {
  const currency = 'USD';

  Widget buildCard(TransactionRecord transaction) {
    final profile = ProfileProvider()..setCurrency(currency);
    return ChangeNotifierProvider<ProfileProvider>.value(
      value: profile,
      child: MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: Center(
            child: SizedBox(
              width: 360,
              child: TransactionCard(
                transaction: transaction,
                onEdit: () {},
                onDelete: () {},
              ),
            ),
          ),
        ),
      ),
    );
  }

  TransactionRecord makeTransaction({
    String title = 'Paycheck',
    String categoryId = 'salary',
    double amount = 1250000,
    TransactionType type = TransactionType.income,
  }) {
    return TransactionRecord(
      id: 'transaction-1',
      userId: 'user-1',
      title: title,
      amount: amount,
      type: type,
      categoryId: categoryId,
      date: DateTime(2026, 12, 18),
    );
  }

  testWidgets('shows income sign, currency, category, and accessible summary',
      (tester) async {
    final semantics = tester.ensureSemantics();
    await tester.pumpWidget(buildCard(makeTransaction()));

    expect(find.text('+USD 1,250,000.00'), findsOneWidget);
    expect(find.text('Salary / Employment'), findsOneWidget);
    expect(
      find.bySemanticsLabel(
        'Income, Paycheck, 1250000.00 USD, December 18, 2026',
      ),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('shows expense with a negative sign', (tester) async {
    await tester.pumpWidget(
      buildCard(
        makeTransaction(
          title: 'Groceries',
          categoryId: 'groceries',
          amount: 45,
          type: TransactionType.expense,
        ),
      ),
    );

    expect(find.text('-USD 45.00'), findsOneWidget);
    expect(find.text('EXPENSE'), findsOneWidget);
    expect(find.text('Groceries'), findsNWidgets(2));
  });

  testWidgets('ellipsizes long titles without overflowing at 360px',
      (tester) async {
    const longTitle =
        'A transaction title that is intentionally longer than sixty characters';
    await tester.pumpWidget(buildCard(makeTransaction(title: longTitle)));

    final title = tester.widget<Text>(find.text(longTitle));
    expect(title.maxLines, 1);
    expect(title.overflow, TextOverflow.ellipsis);
    expect(tester.takeException(), isNull);
  });

  testWidgets('uses Uncategorized for unknown categories and empty titles',
      (tester) async {
    await tester.pumpWidget(
      buildCard(makeTransaction(title: '  ', categoryId: 'unknown-category')),
    );

    expect(find.text('Uncategorized'), findsNWidgets(2));
    expect(tester.takeException(), isNull);
  });
}
