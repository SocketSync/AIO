/// Single beta tester survey response captured during Sprint 4 QA (AIO-271).
class BetaFeedbackEntry {
  final String participantId;
  final int rating;
  final double susScore;
  final int completedTasks;
  final int totalTasks;
  final List<String> issueTags;

  const BetaFeedbackEntry({
    required this.participantId,
    required this.rating,
    required this.susScore,
    required this.completedTasks,
    required this.totalTasks,
    this.issueTags = const [],
  });
}

/// Aggregated quantitative summary of beta testing responses (AIO-271).
class BetaFeedbackSummary {
  final int respondentCount;
  final double meanRating;
  final double meanSusScore;
  final double taskCompletionRatePercent;
  final List<MapEntry<String, int>> topIssueTags;

  const BetaFeedbackSummary({
    required this.respondentCount,
    required this.meanRating,
    required this.meanSusScore,
    required this.taskCompletionRatePercent,
    required this.topIssueTags,
  });
}

/// Utility computing System Usability Scale (SUS), completion rates, mean
/// ratings, and ranked issue tags from beta feedback entries (AIO-271).
class BetaFeedbackAggregator {
  static double _round2(double v) => (v * 100).roundToDouble() / 100;

  /// Converts raw 10-item SUS Likert responses (`1..5`, length 10) into a
  /// normalized `0..100` SUS usability score.
  static double computeSusFromResponses(List<int> responses) {
    if (responses.length != 10) {
      throw ArgumentError('SUS requires exactly 10 Likert responses (1-5).');
    }
    var sum = 0;
    for (var i = 0; i < 10; i++) {
      final score = responses[i].clamp(1, 5);
      sum += i.isEven ? (score - 1) : (5 - score);
    }
    return _round2(sum * 2.5);
  }

  /// Summarizes all [entries], returning zeroed metrics for empty lists.
  static BetaFeedbackSummary summarize(List<BetaFeedbackEntry> entries) {
    if (entries.isEmpty) {
      return const BetaFeedbackSummary(
        respondentCount: 0,
        meanRating: 0.0,
        meanSusScore: 0.0,
        taskCompletionRatePercent: 0.0,
        topIssueTags: [],
      );
    }

    var ratingSum = 0.0;
    var susSum = 0.0;
    var completedSum = 0;
    var totalTasksSum = 0;
    final tagCounts = <String, int>{};

    for (final entry in entries) {
      ratingSum += entry.rating.clamp(1, 5);
      susSum += entry.susScore.clamp(0.0, 100.0);
      completedSum += entry.completedTasks < 0 ? 0 : entry.completedTasks;
      totalTasksSum += entry.totalTasks < 0 ? 0 : entry.totalTasks;
      for (final tag in entry.issueTags) {
        final cleaned = tag.trim().toLowerCase();
        if (cleaned.isEmpty) continue;
        tagCounts[cleaned] = (tagCounts[cleaned] ?? 0) + 1;
      }
    }

    final count = entries.length;
    final completionRate = totalTasksSum > 0
        ? _round2(((completedSum / totalTasksSum) * 100).clamp(0.0, 100.0))
        : 0.0;
    final rankedTags = tagCounts.entries.toList()
      ..sort((a, b) {
        final cmp = b.value.compareTo(a.value);
        return cmp != 0 ? cmp : a.key.compareTo(b.key);
      });

    return BetaFeedbackSummary(
      respondentCount: count,
      meanRating: _round2(ratingSum / count),
      meanSusScore: _round2(susSum / count),
      taskCompletionRatePercent: completionRate,
      topIssueTags: rankedTags,
    );
  }
}
