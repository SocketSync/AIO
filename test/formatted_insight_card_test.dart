import 'package:finwise_app/widgets/formatted_insight_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AIO-172: InsightTextParser & FormattedInsightCard', () {
    test('parses multi-line insight into headline, bullet takeaways, and metric badges', () {
      const raw = '''
Your dining spend rose 18.5% over the past 14 days.
- ZUS Coffee accounted for RM 56.00 across 4 visits.
- Preparing lunch twice weekly could save RM 40.00/mo.
''';
      final parsed = InsightTextParser.parse(raw);

      expect(parsed.headline, 'Your dining spend rose 18.5% over the past 14 days.');
      expect(parsed.takeaways, hasLength(2));
      expect(parsed.takeaways.first, 'ZUS Coffee accounted for RM 56.00 across 4 visits.');
      expect(parsed.highlights, containsAll(<String>['18.5%', 'RM 56.00', 'RM 40.00']));
    });

    test('splits single-paragraph insight by sentences and handles empty string safely', () {
      final parsed = InsightTextParser.parse(
        'Groceries made up 42% of spend at RM 210.00. Keep weekly staples capped at RM 100.00.',
      );
      expect(parsed.headline, 'Groceries made up 42% of spend at RM 210.00.');
      expect(parsed.takeaways, ['Keep weekly staples capped at RM 100.00.']);
      expect(parsed.highlights, ['42%', 'RM 210.00', 'RM 100.00']);

      final emptyParsed = InsightTextParser.parse('   ');
      expect(emptyParsed.headline, 'No insight generated yet.');
      expect(emptyParsed.takeaways, isEmpty);
      expect(emptyParsed.highlights, isEmpty);
    });

    testWidgets('renders headline, metric badges, engine chip, takeaways, and footer',
        (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: FormattedInsightCard(
              title: '14-Day AI Summary',
              engineLabel: 'Gemini 2.5',
              insightText: 'Dining grew 12% to RM 96.00.\n- Brew coffee at home to save RM 30.00.',
              footer: Text('Footer slot'),
            ),
          ),
        ),
      );

      expect(find.text('14-Day AI Summary'), findsOneWidget);
      expect(find.text('Gemini 2.5'), findsOneWidget);
      expect(find.text('Dining grew 12% to RM 96.00.'), findsOneWidget);
      expect(find.text('Brew coffee at home to save RM 30.00.'), findsOneWidget);
      expect(find.text('12%'), findsOneWidget);
      expect(find.text('RM 96.00'), findsOneWidget);
      expect(find.text('Footer slot'), findsOneWidget);
    });
  });
}
