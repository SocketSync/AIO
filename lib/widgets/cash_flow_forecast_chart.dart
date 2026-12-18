import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import '../models/transaction_record.dart';
import '../theme/app_theme.dart';

/// Represents one point in the 6-month cash-flow trajectory (`M-2` .. `M+3`).
class ForecastMonthPoint {
  final DateTime month;
  final double netAmount;
  final double lowerBound;
  final double upperBound;
  final bool isActual;

  const ForecastMonthPoint({
    required this.month,
    required this.netAmount,
    required this.lowerBound,
    required this.upperBound,
    required this.isActual,
  });

  String get shortLabel => DateFormat('MMM').format(month);
  String get fullLabel => DateFormat('MMM yyyy').format(month);
}

/// Dynamic 6-month cash-flow forecast model built from user transactions.
class CashFlowForecastSeries {
  final List<ForecastMonthPoint> points;
  final bool isLowData;
  final double projectedSurplus;

  const CashFlowForecastSeries({
    required this.points,
    required this.isLowData,
    required this.projectedSurplus,
  });

  factory CashFlowForecastSeries.fromTransactions(
    List<TransactionRecord> transactions, {
    required List<DateTime> monthDates,
    required double predictedSurplus,
  }) {
    final normalizedMonths = monthDates.length == 6
        ? monthDates
        : List<DateTime>.generate(
            6,
            (i) {
              final now = DateTime.now();
              return DateTime(now.year, now.month - 2 + i, 1);
            },
          );

    final actualNets = <double>[0, 0, 0];
    var matchingHistoryCount = 0;

    for (final tx in transactions) {
      for (var i = 0; i < 3; i++) {
        final m = normalizedMonths[i];
        if (tx.date.year == m.year && tx.date.month == m.month) {
          matchingHistoryCount++;
          if (tx.isIncome) {
            actualNets[i] += tx.amount;
          } else {
            actualNets[i] -= tx.amount;
          }
        }
      }
    }

    final isLowData = transactions.isEmpty || matchingHistoryCount == 0;
    final baselineNets = isLowData ? <double>[180.0, 310.0, 440.0] : actualNets;
    final targetSurplus = isLowData ? 640.0 : predictedSurplus;
    final anchor = baselineNets[2];
    final spreadBase = math.max(90.0, targetSurplus.abs() * 0.14);

    final points = <ForecastMonthPoint>[];
    for (var i = 0; i < 3; i++) {
      final val = baselineNets[i];
      points.add(ForecastMonthPoint(
        month: normalizedMonths[i],
        netAmount: val,
        lowerBound: val,
        upperBound: val,
        isActual: true,
      ));
    }

    for (var step = 1; step <= 3; step++) {
      final t = step / 3.0;
      final val = anchor + (targetSurplus - anchor) * t;
      final spread = spreadBase * (0.45 + 0.25 * step);
      points.add(ForecastMonthPoint(
        month: normalizedMonths[2 + step],
        netAmount: val,
        lowerBound: val - spread,
        upperBound: val + spread,
        isActual: false,
      ));
    }

    return CashFlowForecastSeries(
      points: points,
      isLowData: isLowData,
      projectedSurplus: targetSurplus,
    );
  }
}

/// Interactive theme-aware cash-flow forecast chart with selectable months and
/// dynamic trajectory rendering in both light and dark modes.
class InteractiveCashFlowForecastChart extends StatefulWidget {
  final List<TransactionRecord> transactions;
  final List<DateTime> monthDates;
  final double predictedSurplus;
  final String surplusLabel;
  final String currency;

  const InteractiveCashFlowForecastChart({
    super.key,
    required this.transactions,
    required this.monthDates,
    required this.predictedSurplus,
    required this.surplusLabel,
    this.currency = 'RM',
  });

  @override
  State<InteractiveCashFlowForecastChart> createState() =>
      _InteractiveCashFlowForecastChartState();
}

class _InteractiveCashFlowForecastChartState
    extends State<InteractiveCashFlowForecastChart> {
  int _selectedIndex = 5;

  String _formatSignedAmount(double value) {
    final formatted = NumberFormat('#,##0.00', 'en_US').format(value.abs());
    if (value == 0) return '${widget.currency} $formatted';
    return '${value > 0 ? '+' : '-'}${widget.currency} $formatted';
  }

  String _buildSummary(CashFlowForecastSeries series) {
    final points = series.points;
    final current = points[2];
    final end = points.last;
    final minimum = points.reduce(
      (a, b) => a.netAmount <= b.netAmount ? a : b,
    );
    final maximum = points.reduce(
      (a, b) => a.netAmount >= b.netAmount ? a : b,
    );
    final difference = end.netAmount - current.netAmount;
    final trend = difference > 0
        ? 'increasing'
        : difference < 0
            ? 'decreasing'
            : 'steady';
    final negativeWarning = minimum.netAmount < 0
        ? ' Warning: net cash flow falls below zero in ${minimum.fullLabel}.'
        : '';
    final sampleNotice = series.isLowData
        ? ' This is a sample projection due to limited data.'
        : '';
    return 'Cash flow forecast from ${points.first.fullLabel} to ${end.fullLabel}. '
        'Current month net flow: ${_formatSignedAmount(current.netAmount)}. '
        'Forecast end: ${_formatSignedAmount(end.netAmount)}; trend is $trend. '
        'Minimum: ${_formatSignedAmount(minimum.netAmount)} in ${minimum.fullLabel}. '
        'Maximum: ${_formatSignedAmount(maximum.netAmount)} in ${maximum.fullLabel}.'
        '$negativeWarning The shaded band shows forecast uncertainty.$sampleNotice';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final colorScheme = theme.colorScheme;

    final series = CashFlowForecastSeries.fromTransactions(
      widget.transactions,
      monthDates: widget.monthDates,
      predictedSurplus: widget.predictedSurplus,
    );

    final hasValidSeries = series.points.length == 6 &&
        series.points.every((point) =>
            point.netAmount.isFinite &&
            point.lowerBound.isFinite &&
            point.upperBound.isFinite);
    if (!hasValidSeries) {
      return Semantics(
        container: true,
        label:
            'Cash flow forecast unavailable because valid values are not available.',
        child: const ExcludeSemantics(
          child: Text(
            'Forecast data is unavailable. Check your transaction values and try again.',
          ),
        ),
      );
    }

    final safeIdx = _selectedIndex.clamp(0, series.points.length - 1);
    final selectedPoint = series.points[safeIdx];
    final summary = _buildSummary(series);

    final primaryLineColor =
        isDark ? const Color(0xFF93C5FD) : AppColors.primary;
    final forecastLineColor =
        isDark ? const Color(0xFF34D399) : AppColors.secondary;
    final chartSurfaceColor = isDark
        ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.45)
        : AppColors.surfaceContainerLow.withValues(alpha: 0.65);
    final mutedTextColor =
        isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569);
    final dividerColor =
        isDark ? const Color(0xFF94A3B8) : const Color(0xFF64748B);
    final selectedValueLabel = _formatSignedAmount(selectedPoint.netAmount);

    return Semantics(
        container: true,
        explicitChildNodes: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (series.isLowData) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isDark
                        ? colorScheme.secondaryContainer.withValues(alpha: 0.3)
                        : AppColors.growthMintSubtle,
                    borderRadius:
                        BorderRadius.circular(AppTheme.pillBorderRadius),
                  ),
                  child: Text(
                    'Sample Projection (Add transactions for live curve)',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: forecastLineColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
            ],

            Semantics(
              key: const ValueKey('forecast-accessible-summary'),
              container: true,
              label: summary,
              child: ExcludeSemantics(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    summary,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: mutedTextColor,
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 2, bottom: 4),
              child: Text(
                'Net cash flow (${widget.currency})',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: mutedTextColor,
                ),
              ),
            ),

            // Interactive Canvas with tap-to-inspect month column
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTapDown: (details) {
                      final width = constraints.maxWidth;
                      if (width <= 0) return;
                      final plotWidth = math.max(1.0, width - 116);
                      final ratio =
                          ((details.localPosition.dx - 100) / plotWidth)
                              .clamp(0.0, 0.999);
                      final idx = (ratio * series.points.length).floor();
                      setState(() => _selectedIndex = idx);
                    },
                    child: Container(
                      height: 164,
                      width: double.infinity,
                      color: chartSurfaceColor,
                      child: CustomPaint(
                        painter: _DynamicForecastChartPainter(
                          series: series,
                          selectedIndex: safeIdx,
                          surplusLabel: widget.surplusLabel,
                          primaryLineColor: primaryLineColor,
                          forecastLineColor: forecastLineColor,
                          gridLineColor: dividerColor,
                          isDark: isDark,
                          currency: widget.currency,
                          textScaler: MediaQuery.textScalerOf(context),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 10),

            // Selectable Month Axis Chips
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(series.points.length, (idx) {
                final pt = series.points[idx];
                final isSelected = idx == safeIdx;
                final baseColor = idx == 2
                    ? primaryLineColor
                    : idx > 2
                        ? forecastLineColor
                        : mutedTextColor;
                return Expanded(
                  child: InkWell(
                    key: Key('forecast_month_$idx'),
                    onTap: () => setState(() => _selectedIndex = idx),
                    borderRadius: BorderRadius.circular(8),
                    child: Semantics(
                      button: true,
                      selected: isSelected,
                      label:
                          '${pt.fullLabel}, ${pt.isActual ? 'actual' : 'forecast'}, net cash flow ${_formatSignedAmount(pt.netAmount)}',
                      child: ExcludeSemantics(
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 5),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? baseColor.withValues(
                                    alpha: isDark ? 0.25 : 0.12)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            pt.shortLabel,
                            maxLines: 1,
                            textAlign: TextAlign.center,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: (isSelected || idx >= 2)
                                  ? FontWeight.bold
                                  : FontWeight.w500,
                              color: baseColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 8),

            // Inline Selected-Month Readout
            Semantics(
              container: true,
              label:
                  'Selected month: ${selectedPoint.fullLabel}, ${selectedPoint.isActual ? 'actual' : 'forecast'}, net cash flow $selectedValueLabel',
              child: ExcludeSemantics(
                child: Container(
                  key: const Key('forecastSelectedReadout'),
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: chartSurfaceColor,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: dividerColor),
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    runSpacing: 4,
                    children: [
                      Text(
                        '${selectedPoint.fullLabel} (${selectedPoint.isActual ? 'Actual' : 'Forecast'})',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isDark
                              ? colorScheme.onSurface
                              : AppColors.onSurface,
                        ),
                      ),
                      Text(
                        'Net: $selectedValueLabel',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: selectedPoint.isActual
                              ? primaryLineColor
                              : forecastLineColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Divider(height: 1, color: dividerColor),
            const SizedBox(height: 10),

            // Legend Row
            SizedBox(
              width: double.infinity,
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 16,
                runSpacing: 6,
                children: [
                  _LegendItem(
                    color: primaryLineColor,
                    label: 'Actual net cash flow',
                    semanticsLabel: 'Actual net cash flow, solid line',
                    isDashed: false,
                    isBox: false,
                    textColor: mutedTextColor,
                  ),
                  _LegendItem(
                    color: forecastLineColor,
                    label: 'Forecast',
                    semanticsLabel: 'Forecast net cash flow, dashed line',
                    isDashed: true,
                    isBox: false,
                    textColor: mutedTextColor,
                  ),
                  _LegendItem(
                    color: forecastLineColor,
                    label: 'Forecast uncertainty',
                    semanticsLabel:
                        'Forecast uncertainty range, shaded band with visible boundary',
                    isDashed: false,
                    isBox: true,
                    textColor: mutedTextColor,
                  ),
                ],
              ),
            ),
            Material(
              color: Colors.transparent,
              child: ExpansionTile(
                key: const ValueKey('forecast-values'),
                tilePadding: EdgeInsets.zero,
                childrenPadding: const EdgeInsets.only(bottom: 8),
                title: Text(
                  'View forecast values',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: mutedTextColor,
                  ),
                ),
                children: [
                  for (final point in series.points)
                    Semantics(
                      label:
                          '${point.fullLabel}, ${point.isActual ? 'actual' : 'forecast'}, net cash flow ${_formatSignedAmount(point.netAmount)}',
                      child: ExcludeSemantics(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 3),
                          child: Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              Text(
                                '${point.fullLabel} (${point.isActual ? 'Actual' : 'Forecast'})',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: mutedTextColor,
                                ),
                              ),
                              Text(
                                _formatSignedAmount(point.netAmount),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: point.isActual
                                      ? primaryLineColor
                                      : forecastLineColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ));
  }
}

class _DynamicForecastChartPainter extends CustomPainter {
  final CashFlowForecastSeries series;
  final int selectedIndex;
  final String surplusLabel;
  final Color primaryLineColor;
  final Color forecastLineColor;
  final Color gridLineColor;
  final bool isDark;
  final String currency;
  final TextScaler textScaler;

  const _DynamicForecastChartPainter({
    required this.series,
    required this.selectedIndex,
    required this.surplusLabel,
    required this.primaryLineColor,
    required this.forecastLineColor,
    required this.gridLineColor,
    required this.isDark,
    required this.currency,
    required this.textScaler,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const leftPad = 100.0;
    const rightPad = 16.0;
    const topPad = 24.0;
    const bottomPad = 18.0;
    final chartW = math.max(1.0, size.width - leftPad - rightPad);
    final chartH = math.max(1.0, size.height - topPad - bottomPad);

    var minVal = double.infinity;
    var maxVal = double.negativeInfinity;
    for (final pt in series.points) {
      minVal = math.min(minVal, pt.lowerBound);
      maxVal = math.max(maxVal, pt.upperBound);
    }
    if ((maxVal - minVal).abs() < 10.0) {
      minVal -= 50;
      maxVal += 50;
    } else {
      final pad = (maxVal - minVal) * 0.14;
      minVal -= pad;
      maxVal += pad;
    }

    double mapY(double val) {
      final norm = (val - minVal) / (maxVal - minVal);
      return topPad + chartH - norm.clamp(0.0, 1.0) * chartH;
    }

    final gridPaint = Paint()
      ..color = gridLineColor
      ..strokeWidth = 1;
    final axisTextColor =
        isDark ? const Color(0xFFCBD5E1) : const Color(0xFF475569);
    for (var i = 0; i < 4; i++) {
      final y = topPad + (chartH / 3) * i;
      canvas.drawLine(
        Offset(leftPad, y),
        Offset(size.width - rightPad, y),
        gridPaint,
      );
      final value = maxVal - ((maxVal - minVal) / 3) * i;
      final magnitude = value.abs();
      final compactValue = magnitude >= 1000000
          ? '${(magnitude / 1000000).toStringAsFixed(1)}M'
          : magnitude >= 1000
              ? '${(magnitude / 1000).toStringAsFixed(1)}K'
              : NumberFormat('#,##0', 'en_US').format(magnitude);
      final label = '$currency ${value < 0 ? '-' : ''}$compactValue';
      final labelPainter = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            color: axisTextColor,
            fontSize: 9,
            fontWeight: FontWeight.w500,
          ),
        ),
        textDirection: TextDirection.ltr,
        textScaler: textScaler,
        maxLines: 1,
        ellipsis: '…',
      )..layout(maxWidth: leftPad - 8);
      labelPainter.paint(
        canvas,
        Offset(leftPad - labelPainter.width - 8, y - labelPainter.height / 2),
      );
    }

    double mapX(int idx) {
      return leftPad + (idx / 5.0) * chartW;
    }

    // Confidence band polygon across M0 .. M+3
    final bandPath = Path();
    for (var i = 2; i < series.points.length; i++) {
      final x = mapX(i);
      final yUpper = mapY(series.points[i].upperBound);
      if (i == 2) {
        bandPath.moveTo(x, yUpper);
      } else {
        bandPath.lineTo(x, yUpper);
      }
    }
    for (var i = series.points.length - 1; i >= 2; i--) {
      bandPath.lineTo(mapX(i), mapY(series.points[i].lowerBound));
    }
    bandPath.close();

    canvas.drawPath(
      bandPath,
      Paint()
        ..color = forecastLineColor.withValues(alpha: isDark ? 0.22 : 0.16)
        ..style = PaintingStyle.fill,
    );
    final upperEdge = Path();
    final lowerEdge = Path();
    for (var i = 2; i < series.points.length; i++) {
      final x = mapX(i);
      final upper = Offset(x, mapY(series.points[i].upperBound));
      final lower = Offset(x, mapY(series.points[i].lowerBound));
      if (i == 2) {
        upperEdge.moveTo(upper.dx, upper.dy);
        lowerEdge.moveTo(lower.dx, lower.dy);
      } else {
        upperEdge.lineTo(upper.dx, upper.dy);
        lowerEdge.lineTo(lower.dx, lower.dy);
      }
    }
    final bandEdgePaint = Paint()
      ..color = forecastLineColor
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    canvas.drawPath(upperEdge, bandEdgePaint);
    canvas.drawPath(lowerEdge, bandEdgePaint);

    // NOW vertical split line
    final nowX = mapX(2);
    final nowPaint = Paint()
      ..color = primaryLineColor.withValues(alpha: 0.8)
      ..strokeWidth = 1.4;
    for (var y = topPad - 4; y < size.height - bottomPad; y += 8) {
      canvas.drawLine(
        Offset(nowX, y),
        Offset(nowX, math.min(y + 4, size.height - bottomPad)),
        nowPaint,
      );
    }

    // Actual solid line (M-2 -> M0)
    final actualPaint = Paint()
      ..color = primaryLineColor
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final actualPath = Path()
      ..moveTo(mapX(0), mapY(series.points[0].netAmount));
    for (var i = 1; i <= 2; i++) {
      final prev = Offset(mapX(i - 1), mapY(series.points[i - 1].netAmount));
      final curr = Offset(mapX(i), mapY(series.points[i].netAmount));
      final midX = (prev.dx + curr.dx) / 2;
      actualPath.cubicTo(midX, prev.dy, midX, curr.dy, curr.dx, curr.dy);
    }
    canvas.drawPath(actualPath, actualPaint);

    // Forecast dashed line (M0 -> M+3)
    final forecastPaint = Paint()
      ..color = forecastLineColor
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    final forecastPath = Path()
      ..moveTo(mapX(2), mapY(series.points[2].netAmount));
    for (var i = 3; i < series.points.length; i++) {
      final prev = Offset(mapX(i - 1), mapY(series.points[i - 1].netAmount));
      final curr = Offset(mapX(i), mapY(series.points[i].netAmount));
      final midX = (prev.dx + curr.dx) / 2;
      forecastPath.cubicTo(midX, prev.dy, midX, curr.dy, curr.dx, curr.dy);
    }
    for (final metric in forecastPath.computeMetrics()) {
      var dist = 0.0;
      while (dist < metric.length) {
        final next = math.min(dist + 6, metric.length);
        canvas.drawPath(metric.extractPath(dist, next), forecastPaint);
        dist += 10;
      }
    }

    // Draw nodes and highlight active selection
    for (var i = 0; i < series.points.length; i++) {
      final center = Offset(mapX(i), mapY(series.points[i].netAmount));
      final color = i <= 2 ? primaryLineColor : forecastLineColor;
      final isSelected = i == selectedIndex;
      if (isSelected) {
        canvas.drawCircle(
          center,
          9,
          Paint()..color = color.withValues(alpha: 0.22),
        );
      }
      canvas.drawCircle(
        center,
        isSelected ? 5.5 : 4.0,
        Paint()..color = color,
      );
    }

    // Endpoint surplus badge
    final maxPillWidth = math.max(1.0, size.width - 12);
    final tp = TextPainter(
      text: TextSpan(
        text: surplusLabel,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
      textScaler: textScaler,
      maxLines: 1,
      ellipsis: '…',
    )..layout(maxWidth: math.max(1.0, maxPillWidth - 18));

    final pillW = math.min(maxPillWidth, tp.width + 18);
    const pillH = 22.0;
    final endPt = Offset(mapX(5), mapY(series.points[5].netAmount));
    final pillX =
        math.max(6.0, math.min(size.width - pillW - 6, endPt.dx - pillW + 4));
    final pillY = (endPt.dy - pillH - 10).clamp(4.0, size.height - pillH - 6);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(pillX, pillY, pillW, pillH),
        const Radius.circular(11),
      ),
      Paint()..color = isDark ? AppColors.secondary : forecastLineColor,
    );
    tp.paint(canvas, Offset(pillX + 9, pillY + (pillH - tp.height) / 2));
  }

  @override
  bool shouldRepaint(covariant _DynamicForecastChartPainter oldDelegate) {
    return oldDelegate.selectedIndex != selectedIndex ||
        oldDelegate.surplusLabel != surplusLabel ||
        oldDelegate.isDark != isDark ||
        oldDelegate.primaryLineColor != primaryLineColor ||
        oldDelegate.forecastLineColor != forecastLineColor ||
        oldDelegate.gridLineColor != gridLineColor ||
        oldDelegate.currency != currency ||
        oldDelegate.textScaler != textScaler ||
        oldDelegate.series.points.length != series.points.length ||
        List.generate(series.points.length, (index) {
          final oldPoint = oldDelegate.series.points[index];
          final point = series.points[index];
          return oldPoint.netAmount != point.netAmount ||
              oldPoint.lowerBound != point.lowerBound ||
              oldPoint.upperBound != point.upperBound;
        }).any((changed) => changed);
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final String semanticsLabel;
  final bool isDashed;
  final bool isBox;
  final Color textColor;

  const _LegendItem({
    required this.color,
    required this.label,
    required this.semanticsLabel,
    required this.isDashed,
    required this.isBox,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    Widget swatch;
    if (isBox) {
      swatch = Container(
        width: 14,
        height: 10,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(3),
          border: Border.all(color: color),
        ),
      );
    } else if (isDashed) {
      swatch = Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 6, height: 3, color: color),
          const SizedBox(width: 3),
          Container(width: 6, height: 3, color: color),
        ],
      );
    } else {
      swatch = Container(
        width: 15,
        height: 3,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(2),
        ),
      );
    }
    return Semantics(
      container: true,
      label: semanticsLabel,
      child: ExcludeSemantics(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            swatch,
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                softWrap: true,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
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
