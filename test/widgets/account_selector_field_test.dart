import 'package:finwise_app/theme/app_theme.dart';
import 'package:finwise_app/utils/account_labels.dart';
import 'package:finwise_app/widgets/account_selector_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget buildField({
    String? accountType,
    String? accountName,
    required void Function(String type, String name) onSelected,
  }) {
    return MaterialApp(
      theme: AppTheme.lightTheme,
      home: Scaffold(
        body: AccountSelectorField(
          accountType: accountType,
          accountName: accountName,
          onSelected: onSelected,
        ),
      ),
    );
  }

  testWidgets('shows E-Wallet category label and subtitle', (tester) async {
    await tester.pumpWidget(buildField(onSelected: (_, __) {}));
    await tester.tap(find.text('Select Account'));
    await tester.pumpAndSettle();

    expect(find.text('E-Wallet'), findsOneWidget);
    expect(find.text("Touch 'n Go, GrabPay, ShopeePay & more"), findsOneWidget);
    expect(find.text('TNG'), findsNothing);
  });

  testWidgets('lists providers and saves selected provider as E-Wallet',
      (tester) async {
    final selected = <String>[];
    await tester.pumpWidget(
      buildField(
        onSelected: (type, name) => selected.add('$type|$name'),
      ),
    );
    await tester.tap(find.text('Select Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('E-Wallet'));
    await tester.pumpAndSettle();

    for (final provider in eWalletProviders) {
      expect(find.text(provider), findsOneWidget);
    }

    await tester.ensureVisible(find.text('GrabPay'));
    await tester.tap(find.text('GrabPay'));
    await tester.pumpAndSettle();

    expect(selected, ['E-Wallet|GrabPay']);
    expect(tester.takeException(), isNull);
  });

  testWidgets('normalizes legacy TNG values for the selected account display',
      (tester) async {
    await tester.pumpWidget(
      buildField(
        accountType: 'TNG',
        accountName: 'TNG eWallet',
        onSelected: (_, __) {},
      ),
    );

    expect(find.text("Touch 'n Go eWallet"), findsOneWidget);
    expect(find.text('E-Wallet'), findsOneWidget);
    expect(find.text('TNG'), findsNothing);
  });
}
