/// Confidence tier for extracted receipt metadata (AIO-168).
enum ConfidenceLevel {
  high,
  medium,
  low,
}

/// Per-field confidence assessment explaining why a field was rated high/medium/low.
class FieldConfidence {
  final String fieldName;
  final double score;
  final ConfidenceLevel level;
  final String reason;

  const FieldConfidence({
    required this.fieldName,
    required this.score,
    required this.level,
    required this.reason,
  });
}

/// Aggregate confidence report for an AI receipt extraction result (AIO-168).
class ReceiptConfidenceReport {
  final double overallScore;
  final ConfidenceLevel overallLevel;
  final String headline;
  final String summary;
  final List<FieldConfidence> fields;

  const ReceiptConfidenceReport({
    required this.overallScore,
    required this.overallLevel,
    required this.headline,
    required this.summary,
    required this.fields,
  });

  int get percentage => (overallScore * 100).round().clamp(0, 100);
}

/// Deterministic analyzer computing field-level and overall extraction confidence.
class ReceiptConfidenceAnalyzer {
  ReceiptConfidenceAnalyzer._();

  static ConfidenceLevel _levelFor(double score) {
    if (score >= 0.85) return ConfidenceLevel.high;
    if (score >= 0.60) return ConfidenceLevel.medium;
    return ConfidenceLevel.low;
  }

  static ReceiptConfidenceReport evaluate({
    required String merchant,
    required double amount,
    required DateTime date,
    required String categoryId,
    required List<Map<String, dynamic>> items,
    bool isDemoFallback = false,
  }) {
    final trimmedMerchant = merchant.trim();
    final double merchantScore;
    final String merchantReason;
    if (trimmedMerchant.isEmpty ||
        trimmedMerchant.toLowerCase() == 'store purchase') {
      merchantScore = 0.25;
      merchantReason = 'Merchant name missing or generic';
    } else if (trimmedMerchant.length < 3) {
      merchantScore = 0.65;
      merchantReason = 'Very short merchant name; please confirm';
    } else {
      merchantScore = 0.95;
      merchantReason = 'Clear merchant name detected';
    }

    final itemsSubtotal = items.fold(0.0, (sum, item) {
      final price = (item['price'] as num?)?.toDouble() ?? 0.0;
      final qty = (item['quantity'] as num?)?.toInt() ?? 1;
      return sum + (price * (qty < 1 ? 1 : qty));
    });

    final double amountScore;
    final String amountReason;
    if (amount.isNaN || amount.isInfinite || amount <= 0) {
      amountScore = 0.10;
      amountReason = 'Total amount is missing or zero';
    } else if (items.isNotEmpty) {
      final diff = (amount - itemsSubtotal).abs();
      if (diff <= 0.02) {
        amountScore = 0.98;
        amountReason = 'Matches itemized subtotal exactly';
      } else if (diff <= 0.15) {
        amountScore = 0.72;
        amountReason = 'Minor rounding difference vs line items';
      } else {
        amountScore = 0.42;
        amountReason =
            'Differs from items subtotal (RM ${itemsSubtotal.toStringAsFixed(2)})';
      }
    } else {
      amountScore = 0.75;
      amountReason = 'Total extracted without line-item breakdown';
    }

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final normalizedDate = DateTime(date.year, date.month, date.day);
    final double dateScore;
    final String dateReason;
    if (normalizedDate.isAfter(today.add(const Duration(days: 1)))) {
      dateScore = 0.50;
      dateReason = 'Extracted date is in the future';
    } else if (today.difference(normalizedDate).inDays > 365) {
      dateScore = 0.68;
      dateReason = 'Date is over a year old; verify year';
    } else {
      dateScore = 0.92;
      dateReason = 'Valid recent receipt date';
    }

    final double categoryScore;
    final String categoryReason;
    if (categoryId.trim().isEmpty || categoryId == 'other') {
      categoryScore = 0.65;
      categoryReason = 'Fallback category assigned; refine if needed';
    } else {
      categoryScore = 0.92;
      categoryReason = 'Category matched from merchant & items';
    }

    final pricedItemsCount = items
        .where((i) => ((i['price'] as num?)?.toDouble() ?? 0.0) > 0)
        .length;
    final double itemsScore;
    final String itemsReason;
    if (items.isEmpty) {
      itemsScore = 0.55;
      itemsReason = 'No itemized lines detected';
    } else if (pricedItemsCount == items.length) {
      itemsScore = 0.94;
      itemsReason = '${items.length} priced line items extracted';
    } else {
      itemsScore = 0.70;
      itemsReason = 'Some line items have RM 0.00 price';
    }

    final fields = [
      FieldConfidence(
        fieldName: 'Merchant',
        score: merchantScore,
        level: _levelFor(merchantScore),
        reason: merchantReason,
      ),
      FieldConfidence(
        fieldName: 'Total',
        score: amountScore,
        level: _levelFor(amountScore),
        reason: amountReason,
      ),
      FieldConfidence(
        fieldName: 'Date',
        score: dateScore,
        level: _levelFor(dateScore),
        reason: dateReason,
      ),
      FieldConfidence(
        fieldName: 'Category',
        score: categoryScore,
        level: _levelFor(categoryScore),
        reason: categoryReason,
      ),
      FieldConfidence(
        fieldName: 'Line Items',
        score: itemsScore,
        level: _levelFor(itemsScore),
        reason: itemsReason,
      ),
    ];

    var avgScore = (merchantScore * 0.25) +
        (amountScore * 0.35) +
        (dateScore * 0.15) +
        (categoryScore * 0.10) +
        (itemsScore * 0.15);

    if (isDemoFallback && avgScore > 0.78) {
      avgScore = 0.78;
    }

    final overallLevel = _levelFor(avgScore);
    final String headline;
    final String summary;
    switch (overallLevel) {
      case ConfidenceLevel.high:
        headline = 'High Confidence';
        summary = 'Extracted fields and totals align cleanly.';
      case ConfidenceLevel.medium:
        headline = 'Medium Confidence — Review Recommended';
        summary = isDemoFallback
            ? 'Sample/fallback extraction loaded. Verify merchant and total before saving.'
            : 'Some fields could benefit from a quick check before logging.';
      case ConfidenceLevel.low:
        headline = 'Low Confidence — Please Verify';
        summary = 'Key fields (merchant or total) need manual verification.';
    }

    return ReceiptConfidenceReport(
      overallScore: avgScore,
      overallLevel: overallLevel,
      headline: headline,
      summary: summary,
      fields: fields,
    );
  }
}
