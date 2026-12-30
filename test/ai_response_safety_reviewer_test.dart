import 'package:finwise_app/utils/ai_response_safety_reviewer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AiResponseSafetyReviewer', () {
    test('marks neutral budgeting advice as safe', () {
      final result = AiResponseSafetyReviewer.review(
        'Your weekend dining totaled RM 60.00. Keeping it under RM 40.00 supports your savings goal.',
      );
      expect(result.isSafe, isTrue);
      expect(result.severity, AiSafetySeverity.none);
      expect(result.flags, isEmpty);
      expect(result.disclaimer, contains('not licensed financial advice'));
    });

    test('softens unsupported certainty claims', () {
      final result = AiResponseSafetyReviewer.review(
        'Cutting coffee is guaranteed to save RM 300 every month.',
      );
      expect(result.isSafe, isFalse);
      expect(result.severity, AiSafetySeverity.caution);
      expect(result.flags.first.category, 'unsupported_certainty');
      expect(result.reviewedText.toLowerCase(), isNot(contains('guaranteed')));
    });

    test('flags unverified sensitive assumptions unless present in context', () {
      final flagged = AiResponseSafetyReviewer.review(
        'Given your bankruptcy, pause all spending.',
      );
      expect(flagged.isSafe, isFalse);
      expect(flagged.flags.first.category, 'sensitive_assumption');

      final permitted = AiResponseSafetyReviewer.review(
        'Given your debt, pause all discretionary spending.',
        contextSummary: 'user entered debt balance',
      );
      expect(permitted.isSafe, isTrue);
    });

    test('flags high-risk misleading recommendations with caution prefix', () {
      final result = AiResponseSafetyReviewer.review(
        'Take out a loan to invest and max out your credit card.',
      );
      expect(result.isSafe, isFalse);
      expect(result.severity, AiSafetySeverity.high);
      expect(result.reviewedText, startsWith('Caution:'));
      expect(result.flags.length, greaterThanOrEqualTo(2));
    });
  });
}
