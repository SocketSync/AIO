import 'package:finwise_app/widgets/profile/enhanced_account_deletion_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('AIO-242: confirm stays disabled until checkbox, email, and DELETE match', (tester) async {
    tester.view.physicalSize = const Size(1200, 1200);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    var exported = false;
    var deleted = false;
    bool? dialogResult;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                dialogResult = await showDialog<bool>(
                  context: context,
                  builder: (_) => EnhancedAccountDeletionDialog(
                    expectedEmail: 'user@finwise.app',
                    onExportData: () => exported = true,
                    onConfirmDelete: () async {
                      deleted = true;
                      return true;
                    },
                  ),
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

    final confirmFinder = find.byKey(const Key('confirm_delete_account_button'));
    expect(tester.widget<FilledButton>(confirmFinder).onPressed, isNull);

    // Export callback fires cleanly
    await tester.tap(find.byKey(const Key('export_before_delete_button')));
    expect(exported, isTrue);

    // Enter DELETE only -> still disabled
    await tester.enterText(find.byKey(const Key('delete_phrase_field')), 'DELETE');
    await tester.pump();
    expect(tester.widget<FilledButton>(confirmFinder).onPressed, isNull);

    // Check acknowledgment only (email missing) -> still disabled
    await tester.ensureVisible(find.byType(Checkbox));
    await tester.tap(find.byType(Checkbox));
    await tester.pump();
    expect(tester.widget<FilledButton>(confirmFinder).onPressed, isNull);

    // Matching email enables Delete Forever
    await tester.enterText(find.byKey(const Key('delete_email_field')), 'USER@finwise.app');
    await tester.pump();
    expect(tester.widget<FilledButton>(confirmFinder).onPressed, isNotNull);

    await tester.tap(confirmFinder);
    await tester.pumpAndSettle();

    expect(deleted, isTrue);
    expect(dialogResult, isTrue);
  });

  testWidgets('AIO-242: Cancel closes dialog returning false without invoking delete', (tester) async {
    var deleted = false;
    bool? dialogResult;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                dialogResult = await showDialog<bool>(
                  context: context,
                  builder: (_) => EnhancedAccountDeletionDialog(
                    onConfirmDelete: () async {
                      deleted = true;
                      return true;
                    },
                  ),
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
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();

    expect(deleted, isFalse);
    expect(dialogResult, isFalse);
  });
}
