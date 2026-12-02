import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/theming/app_palette.dart';

/// The illuminated frame used behind the brand and the introductory previews.
class WelcomeArtwork extends StatelessWidget {
  const WelcomeArtwork({super.key, required this.child});

  static const logoAsset = 'assets/images/app_logo.png';

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(0, -0.35),
          radius: 1.05,
          colors: [Color(0xFF432F70), Color(0xFF201737), Color(0xFF181127)],
        ),
      ),
      child: CustomPaint(painter: const _ArchPainter(), child: child),
    );
  }
}

class _ArchPainter extends CustomPainter {
  const _ArchPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final gold = AppPalette.light.goldBright;
    final ink =
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1;
    final center = size.center(Offset.zero);
    final extent = size.shortestSide;

    for (final scale in [0.74, 0.86, 0.98]) {
      final halfWidth = extent * scale / 2;
      final shoulder = halfWidth * 0.52;
      final top = center.dy - halfWidth * 1.35;
      final path =
          Path()
            ..moveTo(center.dx - halfWidth, size.height)
            ..lineTo(center.dx - halfWidth, top + halfWidth)
            ..quadraticBezierTo(
              center.dx - halfWidth,
              top + shoulder,
              center.dx,
              top,
            )
            ..quadraticBezierTo(
              center.dx + halfWidth,
              top + shoulder,
              center.dx + halfWidth,
              top + halfWidth,
            )
            ..lineTo(center.dx + halfWidth, size.height);
      canvas.drawPath(path, ink..color = gold.withValues(alpha: 0.18));
    }

    final diamond =
        Path()
          ..moveTo(center.dx, center.dy - extent * 0.46 - 4)
          ..relativeLineTo(4, 4)
          ..relativeLineTo(-4, 4)
          ..relativeLineTo(-4, -4)
          ..close();
    canvas.drawPath(diamond, ink..color = gold.withValues(alpha: 0.65));
  }

  @override
  bool shouldRepaint(covariant _ArchPainter oldDelegate) => false;
}
