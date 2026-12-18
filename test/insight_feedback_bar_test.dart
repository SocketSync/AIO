import 'package:finwise_app/widgets/insight_feedback_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AIO-176: InsightFeedbackBar', () {
    testWidgets('submits helpful rating immediately on thumb up tap',
        (WidgetTester tester) async {
      InsightFeedbackSubmission? captured;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: InsightFeedbackBar(
              onFeedbackSubmitted: (submission) => captured = submission,
            ),
          ),
        ),
      );

      expect(find.text('Was this insight helpful?'), findsOneWidget);
      await tester.tap(find.byKey(const Key('insight_thumb_up')));
      await tester.pumpAndSettle();

      expect(captured, isNotNull);
      expect(captured!.rating, InsightFeedbackRating.helpful);
      expect(captured!.reason, isNull);
      expect(
        find.text('Thanks! Feedback saved to improve future insights.'),
        findsOneWidget,
      );
    });

    testWidgets('shows reason chips on thumb down and submits selected reason',
        (WidgetTester tester) async {
      InsightFeedbackSubmission? captured;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: InsightFeedbackBar(
              onFeedbackSubmitted: (submission) => captured = submission,
            ),
          ),
        ),
      );

      await tester.tap(find.byKey(const Key('insight_thumb_down')));
      await tester.pumpAndSettle();

      expect(find.text('Not relevant'), findsOneWidget);
      expect(find.text('Inaccurate amount'), findsOneWidget);
      expect(find.text('Too generic'), findsOneWidget);
      expect(captured, isNull);

      await tester.tap(find.text('Too generic'));
      await tester.pumpAndSettle();

      expect(captured, isNotNull);
      expect(captured!.rating, InsightFeedbackRating.notHelpful);
      expect(captured!.reason, 'Too generic');
      expect(
        find.text('Thanks! We noted "Too generic" to refine insights.'),
        findsOneWidget,
      );
    });
  });
}
