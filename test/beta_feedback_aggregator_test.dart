import 'package:finwise_app/utils/beta_feedback_aggregator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('AIO-271: computeSusFromResponses scores 10-item SUS accurately and rejects invalid length', () {
    // Ideal answers: odd items 5 (+4), even items 1 (+4) -> 40 * 2.5 = 100
    expect(
      BetaFeedbackAggregator.computeSusFromResponses([5, 1, 5, 1, 5, 1, 5, 1, 5, 1]),
      100.0,
    );
    // Neutral answers (all 3) -> 20 * 2.5 = 50
    expect(
      BetaFeedbackAggregator.computeSusFromResponses(List.filled(10, 3)),
      50.0,
    );
    expect(
      () => BetaFeedbackAggregator.computeSusFromResponses([5, 4, 3]),
      throwsArgumentError,
    );
  });

  test('AIO-271: summarize aggregates ratings, SUS, completion rate, and ranked tags', () {
    final summary = BetaFeedbackAggregator.summarize(const [
      BetaFeedbackEntry(
        participantId: 'P1',
        rating: 5,
        susScore: 85.0,
        completedTasks: 5,
        totalTasks: 5,
        issueTags: ['Receipt Latency', 'Dark Mode'],
      ),
      BetaFeedbackEntry(
        participantId: 'P2',
        rating: 4,
        susScore: 75.0,
        completedTasks: 4,
        totalTasks: 5,
        issueTags: ['receipt latency'],
      ),
    ]);

    expect(summary.respondentCount, 2);
    expect(summary.meanRating, 4.5);
    expect(summary.meanSusScore, 80.0);
    expect(summary.taskCompletionRatePercent, 90.0);
    expect(summary.topIssueTags.first.key, 'receipt latency');
    expect(summary.topIssueTags.first.value, 2);
  });

  test('AIO-271: summarize returns zeroed metrics for empty feedback list', () {
    final empty = BetaFeedbackAggregator.summarize(const []);
    expect(empty.respondentCount, 0);
    expect(empty.meanRating, 0.0);
    expect(empty.meanSusScore, 0.0);
    expect(empty.taskCompletionRatePercent, 0.0);
    expect(empty.topIssueTags, isEmpty);
  });
}
