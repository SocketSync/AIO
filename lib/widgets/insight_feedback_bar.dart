import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// User sentiment rating submitted for an AI financial insight (AIO-176).
enum InsightFeedbackRating {
  helpful,
  notHelpful,
}

/// Structured feedback payload captured by [InsightFeedbackBar].
class InsightFeedbackSubmission {
  final InsightFeedbackRating rating;
  final String? reason;
  final DateTime submittedAt;

  const InsightFeedbackSubmission({
    required this.rating,
    this.reason,
    required this.submittedAt,
  });
}

/// Reusable feedback bar with thumbs up/down buttons, optional negative-feedback
/// reason chips, confirmation state, and persistence callback (AIO-176).
class InsightFeedbackBar extends StatefulWidget {
  final InsightFeedbackRating? initialRating;
  final String? initialReason;
  final ValueChanged<InsightFeedbackSubmission>? onFeedbackSubmitted;
  final List<String> reasonOptions;

  static const List<String> defaultReasonOptions = [
    'Not relevant',
    'Inaccurate amount',
    'Too generic',
    'Already knew this',
  ];

  const InsightFeedbackBar({
    super.key,
    this.initialRating,
    this.initialReason,
    this.onFeedbackSubmitted,
    this.reasonOptions = defaultReasonOptions,
  });

  @override
  State<InsightFeedbackBar> createState() => _InsightFeedbackBarState();
}

class _InsightFeedbackBarState extends State<InsightFeedbackBar> {
  InsightFeedbackRating? _selectedRating;
  String? _selectedReason;
  bool _submitted = false;

  @override
  void initState() {
    super.initState();
    _selectedRating = widget.initialRating;
    _selectedReason = widget.initialReason;
    _submitted = widget.initialRating != null;
  }

  void _selectRating(InsightFeedbackRating rating) {
    setState(() {
      _selectedRating = rating;
      if (rating == InsightFeedbackRating.helpful) {
        _selectedReason = null;
        _submitted = true;
      } else {
        _submitted = false;
      }
    });

    if (rating == InsightFeedbackRating.helpful) {
      widget.onFeedbackSubmitted?.call(
        InsightFeedbackSubmission(
          rating: rating,
          submittedAt: DateTime.now(),
        ),
      );
    }
  }

  void _selectReason(String reason) {
    setState(() {
      _selectedReason = reason;
      _submitted = true;
    });
    widget.onFeedbackSubmitted?.call(
      InsightFeedbackSubmission(
        rating: InsightFeedbackRating.notHelpful,
        reason: reason,
        submittedAt: DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isHelpful = _selectedRating == InsightFeedbackRating.helpful;
    final isNotHelpful = _selectedRating == InsightFeedbackRating.notHelpful;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Was this insight helpful?',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                ),
              ),
            ),
            IconButton(
              key: const Key('insight_thumb_up'),
              tooltip: 'Helpful insight',
              visualDensity: VisualDensity.compact,
              onPressed: () => _selectRating(InsightFeedbackRating.helpful),
              icon: Icon(
                isHelpful ? Icons.thumb_up : Icons.thumb_up_outlined,
                size: 18,
                color: isHelpful ? AppColors.secondary : AppColors.textMuted,
              ),
            ),
            IconButton(
              key: const Key('insight_thumb_down'),
              tooltip: 'Not helpful',
              visualDensity: VisualDensity.compact,
              onPressed: () => _selectRating(InsightFeedbackRating.notHelpful),
              icon: Icon(
                isNotHelpful ? Icons.thumb_down : Icons.thumb_down_outlined,
                size: 18,
                color: isNotHelpful ? AppColors.alertCoral : AppColors.textMuted,
              ),
            ),
          ],
        ),
        if (isNotHelpful) ...[
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: widget.reasonOptions.map((reason) {
              final selected = _selectedReason == reason;
              return ChoiceChip(
                label: Text(reason, style: const TextStyle(fontSize: 11)),
                selected: selected,
                selectedColor: AppColors.alertCoralSubtle,
                onSelected: (_) => _selectReason(reason),
              );
            }).toList(),
          ),
        ],
        if (_submitted) ...[
          const SizedBox(height: 6),
          Text(
            isHelpful
                ? 'Thanks! Feedback saved to improve future insights.'
                : 'Thanks! We noted "$_selectedReason" to refine insights.',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.secondary,
            ),
          ),
        ],
      ],
    );
  }
}
