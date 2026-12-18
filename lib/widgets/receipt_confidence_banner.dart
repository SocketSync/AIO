import 'package:flutter/material.dart';
import '../models/receipt_extraction_confidence.dart';
import '../theme/app_theme.dart';

/// Expandable visual confidence banner for extracted receipt fields (AIO-168).
class ReceiptConfidenceBanner extends StatefulWidget {
  final ReceiptConfidenceReport report;

  const ReceiptConfidenceBanner({
    super.key,
    required this.report,
  });

  @override
  State<ReceiptConfidenceBanner> createState() =>
      _ReceiptConfidenceBannerState();
}

class _ReceiptConfidenceBannerState extends State<ReceiptConfidenceBanner> {
  bool _expanded = false;

  Color _colorFor(ConfidenceLevel level) {
    switch (level) {
      case ConfidenceLevel.high:
        return AppColors.secondary;
      case ConfidenceLevel.medium:
        return const Color(0xFFD97706);
      case ConfidenceLevel.low:
        return AppColors.alertCoral;
    }
  }

  IconData _iconFor(ConfidenceLevel level) {
    switch (level) {
      case ConfidenceLevel.high:
        return Icons.verified_rounded;
      case ConfidenceLevel.medium:
        return Icons.fact_check_outlined;
      case ConfidenceLevel.low:
        return Icons.warning_amber_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final report = widget.report;
    final accent = _colorFor(report.overallLevel);

    return Container(
      key: const Key('receipt_confidence_banner'),
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: accent.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(_iconFor(report.overallLevel), color: accent, size: 19),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  report.headline,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: accent,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${report.percentage}%',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: report.overallScore.clamp(0.0, 1.0),
              minHeight: 5,
              backgroundColor: accent.withValues(alpha: 0.16),
              valueColor: AlwaysStoppedAnimation<Color>(accent),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: Text(
                  report.summary,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ),
              TextButton(
                key: const Key('confidence_details_toggle'),
                onPressed: () => setState(() => _expanded = !_expanded),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                ),
                child: Text(
                  _expanded ? 'Hide Details' : 'Field Details',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: accent,
                  ),
                ),
              ),
            ],
          ),
          if (_expanded) ...[
            const Divider(height: 12),
            ...report.fields.map((field) {
              final fColor = _colorFor(field.level);
              return Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(
                  children: [
                    Icon(_iconFor(field.level), size: 14, color: fColor),
                    const SizedBox(width: 6),
                    Text(
                      '${field.fieldName}: ',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        field.reason,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    Text(
                      '${(field.score * 100).round()}%',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: fColor,
                      ),
                    ),
                  ],
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}
