import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:finwise_app/widgets/formatted_ai_text.dart';

void main() {
  group('TextSanitizer & FormattedAiText', () {
    test('strips HTML tags, fw_acc metadata, and JSON envelopes while keeping UTF-8 CJK/Emoji', () {
      const raw = '{"reply":"### 预算总结\\n- **Food & Dining**: RM 123.00<br/><span>Safe ✅</span> [[fw_acc:{\\"id\\":\\"acc_cash\\"}]]"}';
      final cleaned = TextSanitizer.clean(raw);

      expect(cleaned.contains('[[fw_acc:'), isFalse);
      expect(cleaned.contains('<span>'), isFalse);
      expect(cleaned.contains('<br'), isFalse);
      expect(cleaned.contains('预算总结'), isTrue);
      expect(cleaned.contains('RM 123.00'), isTrue);
      expect(cleaned.contains('✅'), isTrue);
    });

    testWidgets('renders Markdown headings, bullets, and bold text without raw syntax markers', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: FormattedAiText(
              text: '### Monthly Insight\n- **Net Savings**: RM 500.00\n<br/><div>Keep going!</div>',
            ),
          ),
        ),
      );

      expect(find.textContaining('Monthly Insight'), findsOneWidget);
      expect(find.textContaining('Net Savings'), findsOneWidget);
      expect(find.textContaining('Keep going!'), findsOneWidget);
      expect(find.textContaining('###'), findsNothing);
      expect(find.textContaining('**'), findsNothing);
      expect(find.textContaining('<div>'), findsNothing);
    });
  });
}
