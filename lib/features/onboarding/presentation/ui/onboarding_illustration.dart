import 'dart:math' as math;

import 'package:flutter/material.dart';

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
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned(
          top: 18,
          bottom: 19,
          width: 276,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFFE8DDF3),
              borderRadius: BorderRadius.circular(100),
            ),
          ),
        ),
        const Positioned(
          bottom: 34,
          width: 248,
          height: 6,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Color(0xFFBAA3CF),
              borderRadius: BorderRadius.all(Radius.circular(6)),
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
          boxShadow: const [
            BoxShadow(
              color: Color(0x46372348),
              blurRadius: 15,
              offset: Offset(0, 8),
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
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned(
          top: 4,
          width: 210,
          height: 210,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFB5DCC9), Color(0xFFDFEFE5)],
              ),
              borderRadius: BorderRadius.circular(105),
            ),
          ),
        ),
        const Positioned(
          top: 31,
          child: Icon(
            Icons.auto_awesome_rounded,
            color: Color(0xFF4F7766),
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
              color: const Color(0xFF224C3F),
              borderRadius: BorderRadius.circular(30),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x40315748),
                  blurRadius: 18,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              child: Row(
                children: [
                  const Icon(
                    Icons.headphones_rounded,
                    color: Color(0xFFF3F9F1),
                    size: 22,
                  ),
                  const SizedBox(width: 13),
                  for (final height in [8.0, 15.0, 21.0, 12.0, 19.0, 10.0, 5.0])
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      width: 3,
                      height: height,
                      decoration: BoxDecoration(
                        color: const Color(0xFFAAD6BE),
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
    return Container(
      width: 105,
      height: 112,
      decoration: BoxDecoration(
        color: const Color(0xFFFFF9E8),
        border: Border.all(color: const Color(0xFFC5AB78), width: 2),
        borderRadius: BorderRadius.circular(11),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33315748),
            blurRadius: 12,
            offset: Offset(0, 7),
          ),
        ],
      ),
      margin: const EdgeInsets.symmetric(horizontal: 1),
      padding: const EdgeInsets.all(13),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          const Icon(
            Icons.diamond_outlined,
            size: 15,
            color: Color(0xFF86673C),
          ),
          for (final width in [65.0, 55.0, 65.0, 44.0])
            Container(height: 2, width: width, color: const Color(0xFFC9B88D)),
        ],
      ),
    );
  }
}

class _WorshipDial extends StatelessWidget {
  const _WorshipDial();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned(
          top: 8,
          width: 276,
          height: 184,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFF2D3B3), Color(0xFFF7EDD9)],
              ),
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
              color: const Color(0xFF432D37),
              border: Border.all(color: const Color(0xFFFFF4E0), width: 5),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x407C4D31),
                  blurRadius: 14,
                  offset: Offset(0, 7),
                ),
              ],
            ),
            child: CustomPaint(painter: const _CompassPainter()),
          ),
        ),
        Positioned(
          bottom: 13,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFFFFF6E7),
              border: Border.all(color: const Color(0xFFE8C6A9)),
              borderRadius: BorderRadius.circular(18),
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
                      child: Icon(
                        icon,
                        color: const Color(0xFF855638),
                        size: 20,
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

class _CompassPainter extends CustomPainter {
  const _CompassPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    final marks =
        Paint()
          ..color = const Color(0xFFDBB48B)
          ..strokeWidth = 1.4
          ..strokeCap = StrokeCap.round;
    for (var index = 0; index < 24; index++) {
      final angle = index * math.pi / 12;
      final direction = Offset(math.cos(angle), math.sin(angle));
      canvas.drawLine(
        center + direction * (radius - (index % 6 == 0 ? 17 : 13)),
        center + direction * (radius - 8),
        marks,
      );
    }

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(math.pi / 5);
    final needle =
        Path()
          ..moveTo(0, -41)
          ..lineTo(10, 0)
          ..lineTo(0, 37)
          ..lineTo(-10, 0)
          ..close();
    canvas.drawPath(needle, Paint()..color = const Color(0xFFE8BB80));
    canvas.drawCircle(
      Offset.zero,
      3.5,
      Paint()..color = const Color(0xFF432D37),
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _CompassPainter oldDelegate) => false;
}
