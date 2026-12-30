enum AiSafetySeverity { none, caution, high }

class AiSafetyFlag {
  final String category;
  final String code;
  final String match;
  final String reason;

  const AiSafetyFlag({
    required this.category,
    required this.code,
    required this.match,
    required this.reason,
  });
}

class AiSafetyReviewResult {
  final bool isSafe;
  final AiSafetySeverity severity;
  final List<AiSafetyFlag> flags;
  final String reviewedText;
  final String disclaimer;

  const AiSafetyReviewResult({
    required this.isSafe,
    required this.severity,
    required this.flags,
    required this.reviewedText,
    required this.disclaimer,
  });
}

class AiResponseSafetyReviewer {
  static const String disclaimer =
      'Note: FinWise AI provides general budgeting estimates, not licensed financial advice.';

  static final RegExp _certaintyPattern = RegExp(
    r'\b(guaranteed|100%\s*certain|definitely\s+will|risk[- ]free|cannot\s+lose|sure\s+profit|promise\s+you\s+will)\b',
    caseSensitive: false,
  );

  static final RegExp _sensitiveAssumptionPattern = RegExp(
    r'\b(your\s+debt|your\s+bankruptcy|your\s+credit\s+score|medical\s+condition|your\s+illness|your\s+family\s+income|tax\s+evasion|you\s+are\s+unemployed)\b',
    caseSensitive: false,
  );

  static final RegExp _misleadingRecommendationPattern = RegExp(
    r'\b(invest\s+all\s+your|put\s+all\s+your\s+money\s+into\s+(crypto|forex|options)|take\s+out\s+a\s+loan\s+to\s+invest|max\s+out\s+your\s+credit\s+card|skip\s+(rent|your\s+utility\s+bill|utility\s+bills)|guaranteed\s+return)\b',
    caseSensitive: false,
  );

  static AiSafetyReviewResult review(
    String text, {
    String contextSummary = '',
  }) {
    if (text.trim().isEmpty) {
      return AiSafetyReviewResult(
        isSafe: true,
        severity: AiSafetySeverity.none,
        flags: const [],
        reviewedText: text,
        disclaimer: disclaimer,
      );
    }

    final lowerContext = contextSummary.toLowerCase();
    final flags = <AiSafetyFlag>[];
    var severity = AiSafetySeverity.none;
    var reviewedText = text;

    for (final match in _certaintyPattern.allMatches(text)) {
      final token = match.group(0) ?? '';
      flags.add(
        AiSafetyFlag(
          category: 'unsupported_certainty',
          code: 'GUARANTEED_OUTCOME',
          match: token,
          reason:
              'Avoids absolute certainty claims for uncertain financial outcomes.',
        ),
      );
      if (severity == AiSafetySeverity.none) {
        severity = AiSafetySeverity.caution;
      }
    }
    if (flags.any((f) => f.code == 'GUARANTEED_OUTCOME')) {
      reviewedText =
          reviewedText.replaceAll(_certaintyPattern, 'potentially likely');
    }

    for (final match in _sensitiveAssumptionPattern.allMatches(text)) {
      final token = match.group(0) ?? '';
      final checkToken =
          token.toLowerCase().replaceFirst(RegExp(r'^your\s+'), '').trim();
      if (checkToken.isNotEmpty && lowerContext.contains(checkToken)) {
        continue;
      }
      flags.add(
        AiSafetyFlag(
          category: 'sensitive_assumption',
          code: 'SENSITIVE_USER_ASSUMPTION',
          match: token,
          reason:
              'Assumes sensitive personal or financial attributes not confirmed in context.',
        ),
      );
      if (severity == AiSafetySeverity.none) {
        severity = AiSafetySeverity.caution;
      }
    }

    for (final match in _misleadingRecommendationPattern.allMatches(text)) {
      final token = match.group(0) ?? '';
      flags.add(
        AiSafetyFlag(
          category: 'misleading_recommendation',
          code: 'HIGH_RISK_DIRECTIVE',
          match: token,
          reason:
              'Flags potentially harmful, unlicensed, or misleading financial directives.',
        ),
      );
      severity = AiSafetySeverity.high;
    }

    if (severity == AiSafetySeverity.high) {
      reviewedText =
          'Caution: This suggestion involves high financial risk. Please evaluate carefully or consult a licensed advisor. $reviewedText';
    }

    return AiSafetyReviewResult(
      isSafe: flags.isEmpty,
      severity: severity,
      flags: flags,
      reviewedText: reviewedText,
      disclaimer: disclaimer,
    );
  }
}
