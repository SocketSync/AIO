import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../utils/receipt_total_validator.dart';

/// Live validation banner comparing receipt total against line items (AIO-171).
class ReceiptTotalValidationBanner extends StatelessWidget {
  final ReceiptTotalValidationResult result;
  final ValueChanged<double>? onUseItemsSubtotal;

  const ReceiptTotalValidationBanner({
    super.key,
    required this.result,
    this.onUseItemsSubtotal,
  });

  @override
  Widget build(BuildContext context) {
    if (result.status == ReceiptTotalValidationStatus.noItems) {
      return const SizedBox.shrink();
    }

    final Color accent;
    final IconData icon;
    switch (result.status) {
      case ReceiptTotalValidationStatus.matched:
        accent = AppColors.secondary;
        icon = Icons.check_circle_outline;
      case ReceiptTotalValidationStatus.minorRoundingDifference:
        accent = const Color(0xFFD97706);
        icon = Icons.info_outline;
      case ReceiptTotalValidationStatus.mismatch:
        accent = AppColors.alertCoral;
        icon = Icons.warning_amber_rounded;
      case ReceiptTotalValidationStatus.noItems:
        accent = AppColors.textMuted;
        icon = Icons.info_outline;
    }

    return Container(
      key: const Key('receipt_total_validation_banner'),
      width: double.infinity,
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: accent.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: accent),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  result.message,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.onSurface,
                    height: 1.3,
                  ),
                ),
              ),
            ],
          ),
          if (result.hasDiscrepancy && onUseItemsSubtotal != null) ...[
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                key: const Key('use_items_subtotal_btn'),
                onPressed: () => onUseItemsSubtotal!(result.itemsSubtotal),
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  foregroundColor: accent,
                ),
                icon: const Icon(Icons.sync_alt, size: 14),
                label: Text(
                  'Use Items Subtotal (RM ${result.itemsSubtotal.toStringAsFixed(2)})',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
