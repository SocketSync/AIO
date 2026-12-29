import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Vector-painted Google "G" mark used on the Google Sign-In button (AIO-72).
class GoogleLogo extends StatelessWidget {
  final double size;

  const GoogleLogo({super.key, this.size = 20});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _GoogleLogoPainter(),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double side = size.shortestSide;
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double strokeWidth = side * 0.21; // 与参考图一致的圆环厚度
    final double radius = (side - strokeWidth) / 2;
    final double outerRadius = radius + strokeWidth / 2;
    final Rect circle = Rect.fromCircle(center: center, radius: radius);

    // 1. 按外圆裁切，确保蓝色横杠右端顺着圆弧收边
    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: center, radius: outerRadius)),
    );

    final Paint arcPaint = Paint()
      ..isAntiAlias = true
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    double deg(double d) => d * math.pi / 180;

    void drawSegment(Color color, double startDeg, double sweepDeg) {
      arcPaint.color = color;
      canvas.drawArc(circle, deg(startDeg), deg(sweepDeg), false, arcPaint);
    }

    // 2. 四段无缝衔接（上一段终点 = 下一段起点）
    drawSegment(const Color(0xFF4285F4), -10, 55);   // 蓝：-10° → 45°
    drawSegment(const Color(0xFF34A853), 45, 100);   // 绿：45° → 145°
    drawSegment(const Color(0xFFFBBC05), 145, 70);   // 黄：145° → 215°
    drawSegment(const Color(0xFFEA4335), 215, 100);  // 红：215° → 315°

    // 3. 蓝色横杠（与圆环同粗，顶部略低于圆心一点更贴近参考图）
    final Paint barPaint = Paint()
      ..isAntiAlias = true
      ..color = const Color(0xFF4285F4);

    canvas.drawRect(
      Rect.fromLTRB(
        center.dx,
        center.dy - strokeWidth * 0.48,
        center.dx + outerRadius,
        center.dy + strokeWidth * 0.52,
      ),
      barPaint,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
