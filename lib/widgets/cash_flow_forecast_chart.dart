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

  const InteractiveCashFlowForecastChart({
    super.key,
    required this.transactions,
    required this.monthDates,
    required this.predictedSurplus,
    required this.surplusLabel,
  });

  @override
  State<InteractiveCashFlowForecastChart> createState() =>
      _InteractiveCashFlowForecastChartState();
}

class _InteractiveCashFlowForecastChartState
    extends State<InteractiveCashFlowForecastChart> {
  int _selectedIndex = 5;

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

    final safeIdx = _selectedIndex.clamp(0, series.points.length - 1);
    final selectedPoint = series.points[safeIdx];
    final moneyFmt = NumberFormat('#,##0.00', 'en_US');

    final primaryLineColor =
        isDark ? const Color(0xFF93C5FD) : AppColors.primary;
    final forecastLineColor =
        isDark ? const Color(0xFF34D399) : AppColors.secondary;
    final chartSurfaceColor = isDark
        ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.45)
        : AppColors.surfaceContainerLow.withValues(alpha: 0.65);
    final mutedTextColor =
        isDark ? colorScheme.onSurfaceVariant : AppColors.textMuted;
    final dividerColor =
        isDark ? colorScheme.outlineVariant : AppColors.surfaceContainerHigh;

    final netSign = selectedPoint.netAmount >= 0 ? '+' : '-';
    final selectedValueLabel =
        '${netSign}RM ${moneyFmt.format(selectedPoint.netAmount.abs())}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (series.isLowData) ...[
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: isDark
                    ? colorScheme.secondaryContainer.withValues(alpha: 0.3)
                    : AppColors.growthMintSubtle,
                borderRadius: BorderRadius.circular(AppTheme.pillBorderRadius),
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
                  final ratio =
                      (details.localPosition.dx / width).clamp(0.0, 0.999);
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
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? baseColor.withValues(alpha: isDark ? 0.25 : 0.12)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      pt.shortLabel,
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
            );
          }),
        ),
        const SizedBox(height: 8),

        // Inline Selected-Month Readout
        Container(
          key: const Key('forecastSelectedReadout'),
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
                '${selectedPoint.fullLabel} (${selectedPoint.isActual ? 'Actual' : 'Projected'})',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: isDark ? colorScheme.onSurface : AppColors.onSurface,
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
                label: 'Actual Surplus',
                isDashed: false,
                isBox: false,
                textColor: mutedTextColor,
              ),
              _LegendItem(
                color: forecastLineColor,
                label: 'AI Forecast',
                isDashed: true,
                isBox: false,
                textColor: mutedTextColor,
              ),
              _LegendItem(
                color: forecastLineColor,
                label: '95% Range',
                isDashed: false,
                isBox: true,
                textColor: mutedTextColor,
              ),
            ],
          ),
        ),
      ],
    );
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

  const _DynamicForecastChartPainter({
    required this.series,
    required this.selectedIndex,
    required this.surplusLabel,
    required this.primaryLineColor,
    required this.forecastLineColor,
    required this.gridLineColor,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const leftPad = 16.0;
    const rightPad = 16.0;
    const topPad = 24.0;
    const bottomPad = 18.0;
    final chartW = math.max(1.0, size.width - leftPad - rightPad);
    final chartH = math.max(1.0, size.height - topPad - bottomPad);

    final gridPaint = Paint()
      ..color = gridLineColor
      ..strokeWidth = 1;

    for (var i = 0; i < 4; i++) {
      final y = topPad + (chartH / 3) * i;
      canvas.drawLine(
        Offset(leftPad, y),
        Offset(size.width - rightPad, y),
        gridPaint,
      );
    }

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

    // NOW vertical split line
    final nowX = mapX(2);
    final nowPaint = Paint()
      ..color = primaryLineColor.withValues(alpha: 0.45)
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
    )..layout();

    final pillW = tp.width + 18;
    const pillH = 22.0;
    final endPt = Offset(mapX(5), mapY(series.points[5].netAmount));
    final pillX = (endPt.dx - pillW + 4).clamp(6.0, size.width - pillW - 6);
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
        oldDelegate.series.points.length != series.points.length;
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  final bool isDashed;
  final bool isBox;
  final Color textColor;

  const _LegendItem({
    required this.color,
    required this.label,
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
          border: Border.all(color: color.withValues(alpha: 0.45)),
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
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        swatch,
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: textColor,
          ),
        ),
      ],
    );
  }
}
