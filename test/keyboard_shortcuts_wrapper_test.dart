import 'package:finwise_app/widgets/keyboard_shortcuts_wrapper.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AIO-193: KeyboardShortcutsWrapper & KeyboardHintBadge', () {
    testWidgets('invokes onEscape, onSubmit, and onFocusSearch shortcuts cleanly',
        (WidgetTester tester) async {
      var escaped = false;
      var submitted = false;
      var focusedSearch = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: KeyboardShortcutsWrapper(
              autofocus: true,
              onEscape: () => escaped = true,
              onSubmit: () => submitted = true,
              onFocusSearch: () => focusedSearch = true,
              child: const Column(
                children: [
                  KeyboardHintBadge(keysLabel: 'Esc', description: 'Close'),
                  Text('Keyboard Ready'),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Esc'), findsOneWidget);
      expect(find.text('Close'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      expect(escaped, isTrue);

      await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
      expect(submitted, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.slash);
      expect(focusedSearch, isTrue);
    });

    testWidgets('does not hijack slash key while user is typing in a TextField',
        (WidgetTester tester) async {
      var focusedSearch = false;
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: KeyboardShortcutsWrapper(
              onFocusSearch: () => focusedSearch = true,
              child: TextField(controller: controller),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(TextField));
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.slash);
      await tester.pump();

      expect(focusedSearch, isFalse);
    });
  });
}
