import 'dart:math' as math;

import 'package:flutter/material.dart';

/// A still compass rose with true north up and a needle pointing
/// [bearing] degrees clockwise from it, a Kaaba mark at its tip.
///
/// Drawn as a map is (east on the right) whatever the text direction.
class QiblaDialPainter extends CustomPainter {
  QiblaDialPainter({
    required this.bearing,
    required this.face,
    required this.ring,
    required this.ticks,
    required this.labels,
    required this.needle,
    required this.kaaba,
    required this.labelStyle,
  });

  final double bearing;
  final Color face;
  final Color ring;
  final Color ticks;
  final Color labels;
  final Color needle;
  final Color kaaba;
  final TextStyle labelStyle;

  /// North, east, south, west in Arabic: شمال، شرق، جنوب، غرب.
  static const List<String> _cardinals = ['ش', 'ق', 'ج', 'غ'];

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2;

    canvas.drawCircle(center, radius, Paint()..color = face);
    canvas.drawCircle(
      center,
      radius - 1,
      Paint()
        ..color = ring
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    final tick =
        Paint()
          ..color = ticks
          ..strokeCap = StrokeCap.round;
    for (var degrees = 0; degrees < 360; degrees += 15) {
      final length =
          degrees % 90 == 0
              ? radius * 0.14
              : degrees % 45 == 0
              ? radius * 0.10
              : radius * 0.06;
      tick.strokeWidth = degrees % 90 == 0 ? 2.2 : 1.2;
      final direction = _direction(degrees.toDouble());
      canvas.drawLine(
        center + direction * (radius - 6),
        center + direction * (radius - 6 - length),
        tick,
      );
    }

    for (var i = 0; i < 4; i++) {
      final painter = TextPainter(
        text: TextSpan(
          text: _cardinals[i],
          style: labelStyle.copyWith(color: labels),
        ),
        textDirection: TextDirection.rtl,
      )..layout();
      final position = center + _direction(i * 90.0) * (radius * 0.66);
      painter.paint(
        canvas,
        position - Offset(painter.width / 2, painter.height / 2),
      );
    }

    final direction = _direction(bearing);
    final normal = Offset(-direction.dy, direction.dx);
    final tip = center + direction * (radius * 0.62);
    final tail = center - direction * (radius * 0.30);
    final halfWidth = radius * 0.07;

    canvas.drawPath(
      Path()
        ..moveTo(tip.dx, tip.dy)
        ..lineTo(
          center.dx + normal.dx * halfWidth,
          center.dy + normal.dy * halfWidth,
        )
        ..lineTo(tail.dx, tail.dy)
        ..lineTo(
          center.dx - normal.dx * halfWidth,
          center.dy - normal.dy * halfWidth,
        )
        ..close(),
      Paint()..color = needle,
    );
    canvas.drawPath(
      Path()
        ..moveTo(tail.dx, tail.dy)
        ..lineTo(
          center.dx + normal.dx * halfWidth,
          center.dy + normal.dy * halfWidth,
        )
        ..lineTo(
          center.dx - normal.dx * halfWidth,
          center.dy - normal.dy * halfWidth,
        )
        ..close(),
      Paint()..color = ticks.withValues(alpha: 0.55),
    );

    final kaabaCenter = center + direction * (radius * 0.80);
    final side = radius * 0.17;
    canvas.save();
    canvas.translate(kaabaCenter.dx, kaabaCenter.dy);
    canvas.rotate(bearing * math.pi / 180);
    final block = Rect.fromCenter(
      center: Offset.zero,
      width: side,
      height: side,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(block, Radius.circular(side * 0.15)),
      Paint()..color = kaaba,
    );
    // The band around the Kaaba, in the dial's face so it reads on the
    // block in both themes.
    canvas.drawRect(
      Rect.fromLTWH(block.left, block.top + side * 0.25, side, side * 0.16),
      Paint()..color = face,
    );
    canvas.restore();

    canvas.drawCircle(center, radius * 0.06, Paint()..color = kaaba);
    canvas.drawCircle(center, radius * 0.03, Paint()..color = needle);
  }

  /// The unit vector [degrees] clockwise from up.
  static Offset _direction(double degrees) {
    final radians = degrees * math.pi / 180;
    return Offset(math.sin(radians), -math.cos(radians));
  }

  @override
  bool shouldRepaint(QiblaDialPainter oldDelegate) =>
      oldDelegate.bearing != bearing ||
      oldDelegate.face != face ||
      oldDelegate.ring != ring ||
      oldDelegate.ticks != ticks ||
      oldDelegate.labels != labels ||
      oldDelegate.needle != needle ||
      oldDelegate.kaaba != kaaba ||
      oldDelegate.labelStyle != labelStyle;
}
