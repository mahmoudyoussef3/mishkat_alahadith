import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Paints the moon as it looks from the northern hemisphere: a dark disc
/// with [illuminatedFraction] of it lit, on the right while [waxing] and on
/// the left while waning.
class MoonPhasePainter extends CustomPainter {
  /// 0 (new moon) to 1 (full moon).
  final double illuminatedFraction;
  final bool waxing;
  final Color litColor;
  final Color shadowColor;
  final Color glowColor;

  const MoonPhasePainter({
    required this.illuminatedFraction,
    required this.waxing,
    required this.litColor,
    required this.shadowColor,
    required this.glowColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final radius = size.shortestSide / 2 * 0.86;
    final center = size.center(Offset.zero);
    final fraction = illuminatedFraction.clamp(0.0, 1.0);

    canvas.drawCircle(
      center,
      radius * (1 + 0.12 * fraction),
      Paint()
        ..color = glowColor.withValues(alpha: glowColor.a * fraction)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, radius * 0.25),
    );
    canvas.drawCircle(center, radius, Paint()..color = shadowColor);

    final lit = litPath(
      center: center,
      radius: radius,
      illuminatedFraction: fraction,
      waxing: waxing,
    );
    canvas.drawPath(lit, Paint()..color = litColor);

    // A few soft maria, only where the disc is lit.
    canvas.save();
    canvas.clipPath(lit);
    final maria =
        Paint()
          ..color = Color.alphaBlend(
            Colors.black.withValues(alpha: 0.09),
            litColor,
          );
    for (final (dx, dy, r) in _maria) {
      canvas.drawCircle(
        center + Offset(dx * radius, dy * radius),
        r * radius,
        maria,
      );
    }
    canvas.restore();

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1, radius * 0.02)
        ..color = litColor.withValues(alpha: 0.35),
    );
  }

  /// Positions and sizes of the maria, as fractions of the radius.
  static const List<(double, double, double)> _maria = [
    (-0.30, -0.28, 0.20),
    (0.18, -0.40, 0.12),
    (0.25, 0.10, 0.22),
    (-0.22, 0.32, 0.14),
    (0.48, 0.46, 0.08),
  ];

  /// The lit part of a disc of [radius] at [center]: the limb on the lit
  /// side, closed by the terminator, a half-ellipse whose width follows
  /// the lit fraction.
  static Path litPath({
    required Offset center,
    required double radius,
    required double illuminatedFraction,
    required bool waxing,
  }) {
    final fraction = illuminatedFraction.clamp(0.0, 1.0);
    final path = Path();
    if (fraction <= 0.005) return path;
    final disc = Rect.fromCircle(center: center, radius: radius);
    if (fraction >= 0.995) return path..addOval(disc);

    final top = Offset(center.dx, center.dy - radius);
    path
      ..moveTo(top.dx, top.dy)
      // Down the lit limb: the right half while waxing, the left waning.
      ..arcTo(disc, -math.pi / 2, waxing ? math.pi : -math.pi, false);

    final halfWidth = radius * (1 - 2 * fraction).abs();
    if (halfWidth < 0.5) return path..close();
    final terminator = Rect.fromCenter(
      center: center,
      width: halfWidth * 2,
      height: radius * 2,
    );
    // Back up the terminator: past the middle towards the dark side when
    // more than half is lit, short of it when less.
    final gibbous = fraction > 0.5;
    return path
      ..arcTo(
        terminator,
        math.pi / 2,
        waxing == gibbous ? math.pi : -math.pi,
        false,
      )
      ..close();
  }

  @override
  bool shouldRepaint(MoonPhasePainter oldDelegate) =>
      oldDelegate.illuminatedFraction != illuminatedFraction ||
      oldDelegate.waxing != waxing ||
      oldDelegate.litColor != litColor ||
      oldDelegate.shadowColor != shadowColor ||
      oldDelegate.glowColor != glowColor;
}
