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
    String? notes,
    String? accountType,
    String? accountName,
  }) {
    return TransactionRecord(
      id: 'transaction-1',
      userId: 'user-1',
      title: title,
      amount: amount,
      type: type,
      categoryId: categoryId,
      date: DateTime(2026, 12, 18),
      notes: notes,
      accountType: accountType,
      accountName: accountName,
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

  testWidgets('shows complete multi-line note when expanded at 360px',
      (tester) async {
    final semantics = tester.ensureSemantics();
    final note =
        'First line of the note.\n${List.filled(8, 'A very long unbroken transaction note ').join()}\nFinal line.';
    await tester.pumpWidget(buildCard(makeTransaction(notes: note)));

    expect(find.text(note), findsNothing);
    await tester.tap(find.byKey(const ValueKey('transaction-card-toggle')));
    await tester.pumpAndSettle();

    expect(find.text(note), findsOneWidget);
    expect(
      tester.getSemantics(find.text(note)).label,
      contains('Transaction note: $note'),
    );
    expect(tester.takeException(), isNull);
    semantics.dispose();
  });

  testWidgets('empty details expand to a clear fallback without rendering null',
      (tester) async {
    await tester.pumpWidget(buildCard(makeTransaction(notes: ' \n\t ')));

    expect(find.text('Details'), findsNothing);
    expect(find.text('null'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('transaction-card-toggle')));
    await tester.pumpAndSettle();
    expect(find.text('Details'), findsOneWidget);
    expect(find.text('No details'), findsOneWidget);
    expect(find.text('null'), findsNothing);
    await tester.tap(find.byKey(const ValueKey('transaction-card-toggle')));
    await tester.pumpAndSettle();
    expect(find.text('Details'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders legacy and new account data with canonical labels',
      (tester) async {
    final legacyTransaction = makeTransaction(
      accountType: 'TNG',
      accountName: 'TNG',
    );
    await tester.pumpWidget(buildCard(makeTransaction()));
    expect(find.text('E-Wallet'), findsNothing);
    expect(find.text('null'), findsNothing);

    await tester.pumpWidget(buildCard(legacyTransaction));
    expect(find.text('E-Wallet'), findsOneWidget);
    expect(find.text("Touch 'n Go eWallet"), findsOneWidget);
    expect(find.text('TNG'), findsNothing);
    expect(legacyTransaction.accountType, 'TNG');

    await tester.pumpWidget(
      buildCard(
        makeTransaction(
          accountType: 'E-Wallet',
          accountName: "Touch 'n Go eWallet",
        ),
      ),
    );

    expect(find.text('E-Wallet'), findsOneWidget);
    expect(find.text("Touch 'n Go eWallet"), findsOneWidget);
    expect(find.text('TNG'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps amount, direction badge, and menu left-aligned',
      (tester) async {
    await tester.pumpWidget(
      buildCard(
        makeTransaction(
          title: 'Large expense',
          amount: 1250000,
          type: TransactionType.expense,
        ),
      ),
    );

    final financeRow = tester.widget<Row>(
      find.byKey(const ValueKey('transaction-card-finance')),
    );
    expect(financeRow.mainAxisAlignment, MainAxisAlignment.start);
    expect(find.text('-USD 1,250,000.00'), findsOneWidget);
    expect(find.text('EXPENSE'), findsOneWidget);
    expect(find.byType(PopupMenuButton<String>), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('menu tap does not expand the transaction card', (tester) async {
    await tester.pumpWidget(
      buildCard(makeTransaction(notes: 'A note with details')),
    );

    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();

    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Details'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
