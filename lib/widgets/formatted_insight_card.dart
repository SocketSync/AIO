import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Parsed structural sections extracted from raw AI insight prose (AIO-172).
class ParsedInsightContent {
  final String headline;
  final List<String> takeaways;
  final List<String> highlights;

  const ParsedInsightContent({
    required this.headline,
    required this.takeaways,
    required this.highlights,
  });
}

/// Splits raw AI insight strings into a headline, scannable bullet takeaways,
/// and extracted currency/percentage metrics for visual highlight badges.
class InsightTextParser {
  static final RegExp _metricRegex = RegExp(
    r'(?:RM|USD|SGD|EUR|GBP|\$)\s?\d[\d,]*(?:\.\d{1,2})?|\d+(?:\.\d+)?%',
    caseSensitive: false,
  );

  static final RegExp _bulletPrefixRegex = RegExp(r'^[-*•]\s+|^\d+[.)]\s+');

  /// Parses [rawText] into structured headline, takeaways, and metric badges.
  static ParsedInsightContent parse(String rawText) {
    final normalized = rawText.replaceAll('\r\n', '\n').trim();
    if (normalized.isEmpty) {
      return const ParsedInsightContent(
        headline: 'No insight generated yet.',
        takeaways: [],
        highlights: [],
      );
    }

    final lines = normalized
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();

    final highlights = <String>[];
    final seenHighlights = <String>{};
    for (final match in _metricRegex.allMatches(normalized)) {
      final token = match.group(0)!.trim();
      if (seenHighlights.add(token.toLowerCase())) {
        highlights.add(token);
      }
    }

    if (lines.length > 1) {
      final headline = lines.first.replaceFirst(_bulletPrefixRegex, '').trim();
      final takeaways = lines
          .skip(1)
          .map((line) => line.replaceFirst(_bulletPrefixRegex, '').trim())
          .where((line) => line.isNotEmpty)
          .toList();
      return ParsedInsightContent(
        headline: headline,
        takeaways: takeaways,
        highlights: highlights,
      );
    }

    final sentences = normalized
        .split(RegExp(r'(?<=[.!?])\s+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();

    if (sentences.isEmpty) {
      return ParsedInsightContent(
        headline: normalized,
        takeaways: const [],
        highlights: highlights,
      );
    }

    return ParsedInsightContent(
      headline: sentences.first,
      takeaways: sentences.skip(1).toList(),
      highlights: highlights,
    );
  }
}

/// Compact pill displaying a highlighted monetary figure or percentage trend.
class InsightHighlightBadge extends StatelessWidget {
  final String label;

  const InsightHighlightBadge({
    super.key,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.growthMintSubtle,
        borderRadius: BorderRadius.circular(AppTheme.pillBorderRadius),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.25)),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppColors.secondary,
        ),
      ),
    );
  }
}

/// Scannable card rendering an AI spending insight with headline typography,
/// metric highlight badges, engine tag, and bulleted action items (AIO-172).
class FormattedInsightCard extends StatelessWidget {
  final String insightText;
  final String engineLabel;
  final String title;
  final Widget? footer;

  const FormattedInsightCard({
    super.key,
    required this.insightText,
    this.engineLabel = 'Gemini AI',
    this.title = 'Smart Spending Summary',
    this.footer,
  });

  @override
  Widget build(BuildContext context) {
    final parsed = InsightTextParser.parse(insightText);

    return Container(
      padding: const EdgeInsets.all(AppTheme.cardPadding),
      decoration: AppTheme.cardDecoration(
        color: AppColors.surfaceContainerLowest,
        borderColor: AppColors.primary.withValues(alpha: 0.14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  size: 16,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: BorderRadius.circular(AppTheme.pillBorderRadius),
                ),
                child: Text(
                  engineLabel,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            parsed.headline,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              height: 1.35,
              color: AppColors.textPrimary,
            ),
          ),
          if (parsed.highlights.isNotEmpty) ...[
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: parsed.highlights
                  .take(4)
                  .map((metric) => InsightHighlightBadge(label: metric))
                  .toList(),
            ),
          ],
          if (parsed.takeaways.isNotEmpty) ...[
            const SizedBox(height: 12),
            ...parsed.takeaways.map(
              (point) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 6),
                      child: Icon(
                        Icons.circle,
                        size: 6,
                        color: AppColors.secondary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        point,
                        style: const TextStyle(
                          fontSize: 13,
                          height: 1.4,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (footer != null) ...[
            const SizedBox(height: 10),
            const Divider(height: 1, color: AppColors.borderNeutral),
            const SizedBox(height: 8),
            footer!,
          ],
        ],
      ),
    );
  }
}
