import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Theme-aware informational disclaimer clarifying that AI-generated insights
/// and forecasts are not professional financial advice (AIO-177).
class InsightDisclaimerBanner extends StatelessWidget {
  final bool compact;
  final String? text;

  static const String defaultMessage =
      'AI insights and forecasts are for informational guidance only and do not constitute licensed financial, tax, or investment advice.';

  const InsightDisclaimerBanner({
    super.key,
    this.compact = false,
    this.text,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark
        ? Colors.white.withValues(alpha: 0.05)
        : AppColors.surfaceContainerLow;
    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.14)
        : AppColors.borderNeutral;
    final textColor =
        isDark ? Colors.white70 : AppColors.textMuted;

    return Semantics(
      label: text ?? defaultMessage,
      child: Container(
        key: const Key('insight_disclaimer_banner'),
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 10 : 12,
          vertical: compact ? 8 : 10,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(compact ? 10 : 12),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.info_outline,
              size: compact ? 14 : 16,
              color: textColor,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text ?? defaultMessage,
                style: TextStyle(
                  fontSize: compact ? 10.5 : 11.5,
                  height: 1.35,
                  color: textColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
