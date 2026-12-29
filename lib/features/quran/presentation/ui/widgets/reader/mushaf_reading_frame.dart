import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:mishkat_almasabih/core/theming/styles.dart';
import 'package:mushaf_text/mushaf_text.dart';

/// The illuminated border of a printed mushaf page, drawn in the page margin
/// around either reading layout.
///
/// A braided band runs between double rules, with an eight-pointed star at
/// each corner and in the middle of each side, and a cartouche at the top
/// and bottom; the lower one carries the page number, as in print.
class MushafReadingFrame extends StatelessWidget {
  const MushafReadingFrame({
    super.key,
    required this.colors,
    required this.page,
    required this.child,
  });

  final MushafColors colors;
  final int page;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Sized with the screen like the rest of the reader, within limits: on
    // a tablet a band scaled all the way would take too much of the page.
    final unit = 1.w.clamp(0.9, 1.4).toDouble();
    return CustomPaint(
      isComplex: true,
      painter: _FramePainter(
        colors: colors,
        unit: unit,
        pageLabel: toArabicNumerals(page),
        // Amiri, the app's Quranic title face: the mushaf's own face draws
        // a bare digit as an ayah marker.
        labelStyle: TextStyles.arabicTitle.copyWith(
          color: colors.accent,
          fontSize: _Frame.labelSize * unit,
          height: 1,
          leadingDistribution: TextLeadingDistribution.even,
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(_Frame.contentInset * unit),
        // The page repaints on every selection and recited ayah; the frame
        // around it need not repaint with it.
        child: RepaintBoundary(child: child),
      ),
    );
  }
}

/// The frame's measures in logical pixels at a unit of 1, each taken from
/// the outer edge of the frame.
abstract final class _Frame {
  static const double outerRule = 0.75;
  static const double bandOuter = 2.5;
  static const double bandWidth = 10;
  static const double bandInner = bandOuter + bandWidth;
  static const double bandCentre = bandOuter + bandWidth / 2;
  static const double innerRule = bandInner + 2;

  /// Clear of the inner rule and of the cartouches that overhang the band.
  static const double contentInset = 18;

  /// Distance between two crossings of the braid's strands.
  static const double braidPitch = 11;

  /// How far each strand swings from the band's centre line.
  static const double braidSwing = bandWidth / 2 - 1.8;

  static const double cornerStar = 7.5;
  static const double sideStar = 5.5;
  static const double cartoucheWidth = 44;
  static const double cartoucheHeight = 14;
  static const double labelSize = 11;
}

class _FramePainter extends CustomPainter {
  _FramePainter({
    required this.colors,
    required this.unit,
    required this.pageLabel,
    required this.labelStyle,
  });

  final MushafColors colors;
  final double unit;
  final String pageLabel;
  final TextStyle labelStyle;

  late final Paint _hairline =
      Paint()
        ..color = colors.gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8 * unit;

  late final Paint _rule =
      Paint()
        ..color = colors.gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4 * unit;

  late final Paint _ink = Paint()..color = colors.gold;

  late final Paint _ground = Paint()..color = colors.banner;

  @override
  void paint(Canvas canvas, Size size) {
    final u = unit;
    final bounds = Offset.zero & size;
    if (bounds.deflate(_Frame.contentInset * u).isEmpty) return;

    final band =
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(bounds.deflate(_Frame.bandOuter * u))
          ..addRect(bounds.deflate(_Frame.bandInner * u));
    // The band's centre line, on which every ornament sits.
    final axis = bounds.deflate(_Frame.bandCentre * u);
    final corners = [
      axis.topLeft,
      axis.topRight,
      axis.bottomRight,
      axis.bottomLeft,
    ];

    canvas.drawPath(band, _ground);

    canvas.save();
    canvas.clipPath(band);
    for (var i = 0; i < corners.length; i++) {
      _drawBraid(canvas, corners[i], corners[(i + 1) % corners.length]);
    }
    // Clears the braid where an ornament will sit, so the two never tangle.
    for (final corner in corners) {
      canvas.drawCircle(corner, (_Frame.cornerStar + 1.5) * u, _ground);
    }
    for (final centre in [axis.centerLeft, axis.centerRight]) {
      canvas.drawCircle(centre, (_Frame.sideStar + 1.5) * u, _ground);
    }
    for (final centre in [axis.topCenter, axis.bottomCenter]) {
      canvas.drawRect(
        Rect.fromCenter(
          center: centre,
          width: (_Frame.cartoucheWidth + 8) * u,
          height: _Frame.bandWidth * u,
        ),
        _ground,
      );
    }
    canvas.restore();

    canvas.drawRect(bounds.deflate(_Frame.outerRule * u), _hairline);
    canvas.drawRect(bounds.deflate(_Frame.bandOuter * u), _rule);
    canvas.drawRect(bounds.deflate(_Frame.bandInner * u), _rule);
    canvas.drawRect(bounds.deflate(_Frame.innerRule * u), _hairline);

    for (final corner in corners) {
      _drawRosette(canvas, corner, _Frame.cornerStar * u);
    }
    for (final centre in [axis.centerLeft, axis.centerRight]) {
      _drawRosette(canvas, centre, _Frame.sideStar * u);
    }

    _drawCartouche(canvas, axis.topCenter);
    _drawStar(canvas, axis.topCenter, 3.8 * u, _ink);
    canvas.drawCircle(axis.topCenter, 1.1 * u, _ground);
    for (final side in [-1, 1]) {
      canvas.drawCircle(
        axis.topCenter.translate(side * 9 * u, 0),
        0.9 * u,
        _ink,
      );
    }

    _drawCartouche(canvas, axis.bottomCenter);
    _drawLabel(canvas, axis.bottomCenter);
  }

  /// Two strands that cross on the band's centre line from [from] to [to],
  /// with a bead in each eye between them and beside each crossing.
  ///
  /// The count of crossings is fitted to the side, and kept even so that
  /// one falls at either end and in the middle, under the ornaments there.
  void _drawBraid(Canvas canvas, Offset from, Offset to) {
    final u = unit;
    final length = (to - from).distance;
    final along = (to - from) / length;
    final across = Offset(-along.dy, along.dx);
    final halves = math.max(
      2,
      2 * (length / (2 * _Frame.braidPitch * u)).round(),
    );
    final half = length / halves;
    final swing = _Frame.braidSwing * u;

    const steps = 10;
    final strands = [Path(), Path()];
    for (var i = 0; i <= halves * steps; i++) {
      final t = i * half / steps;
      final offset = swing * math.sin(math.pi * t / half);
      final onAxis = from + along * t;
      for (final (index, sign) in [(0, 1), (1, -1)]) {
        final point = onAxis + across * (offset * sign);
        if (i == 0) {
          strands[index].moveTo(point.dx, point.dy);
        } else {
          strands[index].lineTo(point.dx, point.dy);
        }
      }
    }
    for (final strand in strands) {
      canvas.drawPath(strand, _hairline);
    }

    for (var k = 0; k < halves; k++) {
      canvas.drawCircle(from + along * (half * (k + 0.5)), 1.2 * u, _ink);
    }
    for (var k = 1; k < halves; k++) {
      final crossing = from + along * (half * k);
      canvas.drawCircle(crossing + across * swing, 0.75 * u, _ink);
      canvas.drawCircle(crossing - across * swing, 0.75 * u, _ink);
    }
  }

  /// An eight-pointed star on the band's ground, ringed, with a gold heart.
  void _drawRosette(Canvas canvas, Offset centre, double radius) {
    _drawStar(canvas, centre, radius, _ground);
    _drawStar(canvas, centre, radius, _hairline);
    canvas.drawCircle(
      centre,
      radius * 0.48,
      Paint()
        ..color = colors.gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7 * unit,
    );
    canvas.drawCircle(centre, radius * 0.24, _ink);
  }

  /// The eight-pointed star of two overlapping squares.
  void _drawStar(Canvas canvas, Offset centre, double radius, Paint paint) {
    // The inner corners of two squares of circumradius [radius], one turned
    // an eighth of a turn on the other.
    final inner = radius * math.cos(math.pi / 4) / math.cos(math.pi / 8);
    final star = Path();
    for (var i = 0; i < 16; i++) {
      final angle = i * math.pi / 8;
      final r = i.isEven ? radius : inner;
      final point = centre + Offset(math.cos(angle), math.sin(angle)) * r;
      if (i == 0) {
        star.moveTo(point.dx, point.dy);
      } else {
        star.lineTo(point.dx, point.dy);
      }
    }
    canvas.drawPath(star..close(), paint);
  }

  /// A cartouche with ogee-pointed ends, a second line inside its edge and
  /// a bead beyond each point.
  void _drawCartouche(Canvas canvas, Offset centre) {
    final u = unit;
    final width = _Frame.cartoucheWidth * u;
    final height = _Frame.cartoucheHeight * u;
    final outline = _cartouche(centre, width, height);
    canvas.drawPath(outline, _ground);
    canvas.drawPath(outline, _rule);
    canvas.drawPath(
      _cartouche(centre, width - 4 * u, height - 4 * u),
      Paint()
        ..color = colors.gold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.6 * u,
    );
    for (final side in [-1, 1]) {
      canvas.drawCircle(
        centre.translate(side * (width / 2 + 2.2 * u), 0),
        0.9 * u,
        _ink,
      );
    }
  }

  Path _cartouche(Offset centre, double width, double height) {
    final left = centre.dx - width / 2;
    final right = centre.dx + width / 2;
    final top = centre.dy - height / 2;
    final bottom = centre.dy + height / 2;
    // Each end leaves its point level, turns, and meets the long side
    // level again: an S-curve, as on the printed page.
    final shoulder = height * 0.9;
    final mid = centre.dy;
    return Path()
      ..moveTo(left, mid)
      ..cubicTo(
        left + shoulder * 0.55,
        mid,
        left + shoulder * 0.4,
        top,
        left + shoulder,
        top,
      )
      ..lineTo(right - shoulder, top)
      ..cubicTo(
        right - shoulder * 0.4,
        top,
        right - shoulder * 0.55,
        mid,
        right,
        mid,
      )
      ..cubicTo(
        right - shoulder * 0.55,
        mid,
        right - shoulder * 0.4,
        bottom,
        right - shoulder,
        bottom,
      )
      ..lineTo(left + shoulder, bottom)
      ..cubicTo(
        left + shoulder * 0.4,
        bottom,
        left + shoulder * 0.55,
        mid,
        left,
        mid,
      )
      ..close();
  }

  void _drawLabel(Canvas canvas, Offset centre) {
    final label = TextPainter(
      text: TextSpan(text: pageLabel, style: labelStyle),
      textAlign: TextAlign.center,
      textDirection: TextDirection.rtl,
      textScaler: TextScaler.noScaling,
      maxLines: 1,
    )..layout();
    label.paint(canvas, centre - Offset(label.width / 2, label.height / 2));
    label.dispose();
  }

  @override
  bool shouldRepaint(_FramePainter oldDelegate) =>
      oldDelegate.colors != colors ||
      oldDelegate.unit != unit ||
      oldDelegate.pageLabel != pageLabel ||
      oldDelegate.labelStyle != labelStyle;
}
