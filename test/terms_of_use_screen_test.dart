import 'package:finwise_app/screens/terms_of_use_screen.dart';
import 'package:finwise_app/widgets/profile/data_privacy_section.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('TermsOfUseScreen displays title and required policy sections',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: TermsOfUseScreen(),
      ),
    );

    expect(find.text('Terms of Use'), findsOneWidget);
    expect(find.text('FinWise Terms of Use'), findsOneWidget);
    expect(find.text('1. Acceptance of Terms'), findsOneWidget);
    expect(find.text('2. Educational & Budgeting Scope'), findsOneWidget);
    expect(find.text('5. User Data, Export & Account Deletion'), findsOneWidget);
    expect(find.text('7. Contact & Effective Date'), findsOneWidget);
  });

  testWidgets('DataPrivacySection Terms of Use button navigates to /terms',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        routes: {
          '/terms': (_) => const TermsOfUseScreen(),
        },
        home: Scaffold(
          body: DataPrivacySection(
            isExporting: false,
            onExport: () {},
          ),
        ),
      ),
    );

    expect(find.text('Terms of Use'), findsOneWidget);
    await tester.tap(find.text('Terms of Use'));
    await tester.pumpAndSettle();

    expect(find.text('FinWise Terms of Use'), findsOneWidget);
  });
}
