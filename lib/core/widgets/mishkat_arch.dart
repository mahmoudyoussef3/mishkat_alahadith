import 'package:flutter/material.dart';

/// The design system's one motif: the mishkat, the lamp niche of Sūrat
/// an-Nūr, drawn as a line arch with a hanging lamp.
///
/// It frames the hadith of the day, empty states and the splash, and
/// appears nowhere else. Decorative, so it is excluded from semantics.
class MishkatArch extends StatelessWidget {
  const MishkatArch({
    super.key,
    required this.color,
    this.width = 56,
    this.strokeWidth = 1.5,
    this.showLamp = true,
  });

  final Color color;

  /// Width of the arch; its height follows the 7:9 niche proportion.
  final double width;
  final double strokeWidth;
  final bool showLamp;

  static const double _aspect = 36 / 28;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        width: width,
        height: width * _aspect,
        child: CustomPaint(
          painter: _ArchPainter(
            color: color,
            strokeWidth: strokeWidth,
            showLamp: showLamp,
          ),
        ),
      ),
    );
  }
}

class _ArchPainter extends CustomPainter {
  const _ArchPainter({
    required this.color,
    required this.strokeWidth,
    required this.showLamp,
  });

  final Color color;
  final double strokeWidth;
  final bool showLamp;

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn on a 28×36 grid and scaled, matching the design's SVG.
    final sx = size.width / 28;
    final sy = size.height / 36;
    Offset p(double x, double y) => Offset(x * sx, y * sy);

    final paint =
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round;

    final arch =
        Path()
          ..moveTo(p(2, 35).dx, p(2, 35).dy)
          ..lineTo(p(2, 15).dx, p(2, 15).dy)
          ..cubicTo(p(2, 8).dx, p(2, 8).dy, p(8, 3).dx, p(8, 3).dy,
              p(14, 1.5).dx, p(14, 1.5).dy)
          ..cubicTo(p(20, 3).dx, p(20, 3).dy, p(26, 8).dx, p(26, 8).dy,
              p(26, 15).dx, p(26, 15).dy)
          ..lineTo(p(26, 35).dx, p(26, 35).dy);
    canvas.drawPath(arch, paint);

    if (!showLamp) return;
    canvas.drawLine(p(14, 8), p(14, 14), paint);
    final lamp =
        Path()
          ..moveTo(p(9.5, 14).dx, p(9.5, 14).dy)
          ..lineTo(p(18.5, 14).dx, p(18.5, 14).dy)
          ..lineTo(p(17, 21).dx, p(17, 21).dy)
          ..arcToPoint(
            p(11, 21),
            radius: Radius.elliptical(3 * sx, 3 * sy),
          )
          ..close();
    canvas.drawPath(lamp, paint);
    canvas.drawLine(p(14, 25), p(14, 27), paint);
  }

  @override
  bool shouldRepaint(_ArchPainter oldDelegate) =>
      color != oldDelegate.color ||
      strokeWidth != oldDelegate.strokeWidth ||
      showLamp != oldDelegate.showLamp;
}
