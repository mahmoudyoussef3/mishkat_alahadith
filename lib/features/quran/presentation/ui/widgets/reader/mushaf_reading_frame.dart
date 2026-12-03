import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Draws a geometric border in the page margin around either reading layout.
class MushafReadingFrame extends StatelessWidget {
  const MushafReadingFrame({
    super.key,
    required this.color,
    required this.child,
  });

  final Color color;
  final Widget child;

  static const double _margin = 14;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _FramePainter(color),
      child: Padding(padding: const EdgeInsets.all(_margin), child: child),
    );
  }
}

class _FramePainter extends CustomPainter {
  const _FramePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    const bandWidth = 8.0;
    final outer = (Offset.zero & size).deflate(2);
    final inner = outer.deflate(bandWidth);
    if (inner.isEmpty) return;

    final band =
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(outer)
          ..addRect(inner);
    canvas.drawPath(band, Paint()..color = color.withValues(alpha: 0.10));

    final rule =
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.8;
    canvas.drawRect(outer, rule);
    canvas.drawRect(inner, rule);

    final axis = outer.deflate(bandWidth / 2);
    for (final corner in [
      axis.topLeft,
      axis.topRight,
      axis.bottomLeft,
      axis.bottomRight,
    ]) {
      canvas.save();
      canvas.translate(corner.dx, corner.dy);
      final square = Rect.fromCenter(center: Offset.zero, width: 6, height: 6);
      canvas.drawRect(square, rule);
      canvas.rotate(math.pi / 4);
      canvas.drawRect(square, rule);
      canvas.restore();
    }

    for (final center in [
      axis.topCenter,
      axis.bottomCenter,
      axis.centerLeft,
      axis.centerRight,
    ]) {
      _drawDiamond(canvas, center, rule);
    }
  }

  void _drawDiamond(Canvas canvas, Offset center, Paint paint) {
    final diamond =
        Path()
          ..moveTo(center.dx, center.dy - 3)
          ..lineTo(center.dx + 3, center.dy)
          ..lineTo(center.dx, center.dy + 3)
          ..lineTo(center.dx - 3, center.dy)
          ..close();
    canvas.drawPath(diamond, paint);
  }

  @override
  bool shouldRepaint(_FramePainter oldDelegate) => oldDelegate.color != color;
}
