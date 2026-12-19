import 'package:finwise_app/widgets/confirm_destructive_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AIO-190: ConfirmDestructiveDialog', () {
    testWidgets('returns false on cancel and true on simple confirmation',
        (WidgetTester tester) async {
      bool? lastResult;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () async {
                  lastResult = await ConfirmDestructiveDialog.show(
                    context,
                    title: 'Delete Transaction?',
                    message: 'This action cannot be undone.',
                    consequences: const ['Removes record from monthly totals'],
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(find.text('Delete Transaction?'), findsOneWidget);
      expect(find.text('Removes record from monthly totals'), findsOneWidget);

      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(lastResult, isFalse);

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Confirm Delete'));
      await tester.pumpAndSettle();
      expect(lastResult, isTrue);
    });

    testWidgets('gates confirm button until required phrase matches',
        (WidgetTester tester) async {
      bool? confirmed;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: ElevatedButton(
                onPressed: () async {
                  confirmed = await ConfirmDestructiveDialog.show(
                    context,
                    title: 'Delete Account',
                    message: 'All data will be erased.',
                    confirmLabel: 'Permanently Delete',
                    requiredConfirmationText: 'DELETE',
                  );
                },
                child: const Text('Trigger'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Trigger'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Permanently Delete'));
      await tester.pump();
      expect(find.text('Delete Account'), findsOneWidget);
      expect(confirmed, isNull);

      await tester.enterText(
        find.byKey(const Key('confirm_destructive_phrase_input')),
        'delete',
      );
      await tester.pump();

      await tester.tap(find.text('Permanently Delete'));
      await tester.pumpAndSettle();
      expect(confirmed, isTrue);
    });
  });
}
