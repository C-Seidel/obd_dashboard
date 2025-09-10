import 'dart:math';
import 'package:flutter/material.dart';

class SparklinePainter2 extends CustomPainter {
  final List<double> values;
  const SparklinePainter2(this.values);

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..color = Colors.lightBlueAccent;

    if (values.isEmpty) return;

    final double maxV = values.reduce(max);
    final double minV = values.reduce(min);
    final double range = (maxV - minV) == 0 ? 1.0 : (maxV - minV);

    final path = Path();
    final count = values.length;
    for (var i = 0; i < count; i++) {
      final x = (i / max(1, count - 1)) * size.width;
      final y = size.height - ((values[i] - minV) / range) * size.height;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    if (count == 1) {
      final center = Offset(size.width * 0.5, size.height * 0.5);
      canvas.drawCircle(center, 2.5, paint);
    } else {
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant SparklinePainter2 old) {
    return !identical(old.values, values) || old.values.length != values.length;
  }
}
