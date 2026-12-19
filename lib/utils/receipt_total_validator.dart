/// Comparison status between the declared receipt total and itemized sum (AIO-171).
enum ReceiptTotalValidationStatus {
  noItems,
  matched,
  minorRoundingDifference,
  mismatch,
}

/// Result of comparing [declaredTotal] against the sum of extracted line items.
class ReceiptTotalValidationResult {
  final ReceiptTotalValidationStatus status;
  final double declaredTotal;
  final double itemsSubtotal;
  final double difference;
  final String message;

  const ReceiptTotalValidationResult({
    required this.status,
    required this.declaredTotal,
    required this.itemsSubtotal,
    required this.difference,
    required this.message,
  });

  double get absDifference => difference.abs();
  bool get hasDiscrepancy =>
      status == ReceiptTotalValidationStatus.minorRoundingDifference ||
      status == ReceiptTotalValidationStatus.mismatch;
}

/// Validates receipt total against line-item quantities and unit prices (AIO-171).
class ReceiptTotalValidator {
  ReceiptTotalValidator._();

  static double _round2(double value) => (value * 100).roundToDouble() / 100;

  static ReceiptTotalValidationResult validate({
    required double declaredTotal,
    required List<Map<String, dynamic>> items,
  }) {
    final safeTotal =
        declaredTotal.isFinite && declaredTotal >= 0 ? _round2(declaredTotal) : 0.0;

    if (items.isEmpty) {
      return ReceiptTotalValidationResult(
        status: ReceiptTotalValidationStatus.noItems,
        declaredTotal: safeTotal,
        itemsSubtotal: 0.0,
        difference: safeTotal,
        message: 'No line items to cross-check against total.',
      );
    }

    double rawSubtotal = 0.0;
    for (final item in items) {
      final price = (item['price'] as num?)?.toDouble() ??
          double.tryParse((item['price'] ?? '0').toString()) ??
          0.0;
      final qty = (item['quantity'] as num?)?.toInt() ??
          int.tryParse((item['quantity'] ?? '1').toString()) ??
          1;
      final safePrice = price.isFinite && price > 0 ? price : 0.0;
      final safeQty = qty < 1 ? 1 : qty;
      rawSubtotal += safePrice * safeQty;
    }

    final itemsSubtotal = _round2(rawSubtotal);
    final diff = _round2(safeTotal - itemsSubtotal);
    final absDiff = diff.abs();

    if (absDiff <= 0.01) {
      return ReceiptTotalValidationResult(
        status: ReceiptTotalValidationStatus.matched,
        declaredTotal: safeTotal,
        itemsSubtotal: itemsSubtotal,
        difference: diff,
        message:
            'Items subtotal (RM ${itemsSubtotal.toStringAsFixed(2)}) matches receipt total.',
      );
    }

    if (absDiff <= 0.10) {
      return ReceiptTotalValidationResult(
        status: ReceiptTotalValidationStatus.minorRoundingDifference,
        declaredTotal: safeTotal,
        itemsSubtotal: itemsSubtotal,
        difference: diff,
        message:
            'Minor rounding difference of RM ${absDiff.toStringAsFixed(2)} (items RM ${itemsSubtotal.toStringAsFixed(2)} vs total RM ${safeTotal.toStringAsFixed(2)}).',
      );
    }

    final direction = diff > 0
        ? 'Receipt total is RM ${absDiff.toStringAsFixed(2)} higher (e.g. tax, service charge, or missing item).'
        : 'Receipt total is RM ${absDiff.toStringAsFixed(2)} lower (e.g. discount, voucher, or item typo).';

    return ReceiptTotalValidationResult(
      status: ReceiptTotalValidationStatus.mismatch,
      declaredTotal: safeTotal,
      itemsSubtotal: itemsSubtotal,
      difference: diff,
      message:
          'Items subtotal is RM ${itemsSubtotal.toStringAsFixed(2)}, but total is RM ${safeTotal.toStringAsFixed(2)}. $direction',
    );
  }
}
