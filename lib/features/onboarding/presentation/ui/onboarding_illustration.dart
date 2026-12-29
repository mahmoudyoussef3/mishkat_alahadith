import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mishkat_almasabih/core/theming/app_palette.dart';

/// The palette the onboarding is drawn in, taken from the theme so the
/// pages follow light and dark before the app's palette scope exists.
AppPalette _paletteOf(BuildContext context) =>
    Theme.of(context).brightness == Brightness.dark
        ? AppPalette.dark
        : AppPalette.light;

enum OnboardingTopic { hadith, quran, worship }

class OnboardingIllustration extends StatelessWidget {
  const OnboardingIllustration({
    super.key,
    required this.topic,
    required this.height,
  });

  final OnboardingTopic topic;
  final double height;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        child: FittedBox(
          child: SizedBox(
            width: 320,
            height: 232,
            child: switch (topic) {
              OnboardingTopic.hadith => const _HadithShelf(),
              OnboardingTopic.quran => const _QuranSpread(),
              OnboardingTopic.worship => const _WorshipDial(),
            },
          ),
        ),
      ),
    );
  }
}

class _HadithShelf extends StatelessWidget {
  const _HadithShelf();

  @override
  Widget build(BuildContext context) {
    final palette = _paletteOf(context);
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned(
          top: 18,
          bottom: 19,
          width: 276,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: palette.primarySoft,
              borderRadius: BorderRadius.circular(100),
            ),
          ),
        ),
        Positioned(
          bottom: 34,
          width: 248,
          height: 6,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: palette.mediumGray,
              borderRadius: const BorderRadius.all(Radius.circular(6)),
            ),
          ),
        ),
        const PositionedDirectional(
          start: 45,
          bottom: 43,
          child: _BookCover(name: 'sahih-muslim', angle: 0.14, height: 132),
        ),
        const PositionedDirectional(
          end: 45,
          bottom: 43,
          child: _BookCover(name: 'riyad_assalihin', angle: -0.14, height: 132),
        ),
        const Positioned(
          bottom: 41,
          child: _BookCover(name: 'sahih-bukhari', angle: 0, height: 164),
        ),
      ],
    );
  }
}

class _BookCover extends StatelessWidget {
  const _BookCover({
    required this.name,
    required this.angle,
    required this.height,
  });

  final String name;
  final double angle;
  final double height;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: angle,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5),
          boxShadow: [
            BoxShadow(
              color: _paletteOf(context).coverShadow,
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: Image.asset(
            'assets/images/book_covers/$name.jpeg',
            width: height * 0.68,
            height: height,
            fit: BoxFit.cover,
            cacheHeight: 492,
          ),
        ),
      ),
    );
  }
}

class _QuranSpread extends StatelessWidget {
  const _QuranSpread();

  @override
  Widget build(BuildContext context) {
    final palette = _paletteOf(context);
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned(
          top: 4,
          width: 210,
          height: 210,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: palette.goldSoft,
              borderRadius: BorderRadius.circular(105),
            ),
          ),
        ),
        Positioned(
          top: 31,
          child: Icon(
            Icons.auto_awesome_rounded,
            color: palette.primaryGold,
            size: 23,
          ),
        ),
        Positioned(
          top: 70,
          child: Row(
            textDirection: TextDirection.ltr,
            children: [
              Transform.rotate(angle: 0.1, child: const _OpenPage()),
              Transform.rotate(angle: -0.1, child: const _OpenPage()),
            ],
          ),
        ),
        Positioned(
          bottom: 16,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: palette.heroBackground,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              child: Row(
                children: [
                  Icon(
                    Icons.headphones_rounded,
                    color: palette.onHeader,
                    size: 22,
                  ),
                  const SizedBox(width: 13),
                  for (final height in [8.0, 15.0, 21.0, 12.0, 19.0, 10.0, 5.0])
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      width: 3,
                      height: height,
                      decoration: BoxDecoration(
                        color: palette.goldBright,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _OpenPage extends StatelessWidget {
  const _OpenPage();

  @override
  Widget build(BuildContext context) {
    final palette = _paletteOf(context);
    return Container(
      width: 105,
      height: 112,
      decoration: BoxDecoration(
        color: palette.cardBackground,
        border: Border.all(color: palette.ornament, width: 2),
        borderRadius: BorderRadius.circular(11),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 1),
      padding: const EdgeInsets.all(13),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Icon(Icons.diamond_outlined, size: 15, color: palette.ornamentInk),
          for (final width in [65.0, 55.0, 65.0, 44.0])
            Container(height: 2, width: width, color: palette.ornament),
        ],
      ),
    );
  }
}

class _WorshipDial extends StatelessWidget {
  const _WorshipDial();

  @override
  Widget build(BuildContext context) {
    final palette = _paletteOf(context);
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned(
          top: 8,
          width: 276,
          height: 184,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: palette.primarySoft,
              borderRadius: BorderRadius.circular(95),
            ),
          ),
        ),
        Positioned(
          top: 24,
          child: Container(
            width: 148,
            height: 148,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: palette.heroBackground,
              border: Border.all(color: palette.cardBackground, width: 5),
            ),
            child: CustomPaint(
              painter: _CompassPainter(
                marks: palette.onHeaderMuted,
                needle: palette.onHeader,
                pivot: palette.heroBackground,
              ),
            ),
          ),
        ),
        Positioned(
          bottom: 13,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: palette.cardBackground,
              border: Border.all(color: palette.border),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
              child: Row(
                children: [
                  for (final icon in [
                    Icons.wb_twilight_rounded,
                    Icons.light_mode_outlined,
                    Icons.wb_sunny_outlined,
                    Icons.wb_cloudy_outlined,
                    Icons.nightlight_outlined,
                  ])
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Icon(icon, color: palette.purpleText, size: 20),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CompassPainter extends CustomPainter {
  const _CompassPainter({
    required this.marks,
    required this.needle,
    required this.pivot,
  });

  final Color marks;
  final Color needle;
  final Color pivot;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final markPaint =
        Paint()
          ..color = marks
          ..strokeWidth = 1.4
          ..strokeCap = StrokeCap.round;
    for (var index = 0; index < 24; index++) {
      final angle = index * math.pi / 12;
      final direction = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        center + direction * (radius - (index % 6 == 0 ? 17 : 13)),
        center + direction * (radius - 8),
        markPaint,
      );
    }

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(math.pi / 5);
    final needlePath =
        Path()
          ..moveTo(0, -41)
          ..lineTo(10, 0)
          ..lineTo(0, 37)
          ..lineTo(-10, 0)
          ..close();
    canvas.drawPath(needlePath, Paint()..color = needle);
    canvas.drawCircle(Offset.zero, 3.5, Paint()..color = pivot);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CompassPainter oldDelegate) =>
      oldDelegate.marks != marks ||
      oldDelegate.needle != needle ||
      oldDelegate.pivot != pivot;
}
