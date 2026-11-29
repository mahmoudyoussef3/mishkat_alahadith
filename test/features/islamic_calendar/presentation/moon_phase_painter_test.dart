import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/presentation/ui/widgets/moon_phase_painter.dart';

void main() {
  const center = Offset(50, 50);
  const radius = 40.0;
  // Points well inside the disc, near its right and left edges.
  const right = Offset(85, 50);
  const left = Offset(15, 50);
  const middle = Offset(50, 50);

  Path lit(double fraction, {required bool waxing}) => MoonPhasePainter.litPath(
    center: center,
    radius: radius,
    illuminatedFraction: fraction,
    waxing: waxing,
  );

  test('a waxing crescent is lit on the right only', () {
    final path = lit(0.2, waxing: true);

    expect(path.contains(right), isTrue);
    expect(path.contains(middle), isFalse);
    expect(path.contains(left), isFalse);
  });

  test('a waning crescent is lit on the left only', () {
    final path = lit(0.2, waxing: false);

    expect(path.contains(left), isTrue);
    expect(path.contains(middle), isFalse);
    expect(path.contains(right), isFalse);
  });

  test('a waxing gibbous is lit past the middle', () {
    final path = lit(0.8, waxing: true);

    expect(path.contains(right), isTrue);
    expect(path.contains(middle), isTrue);
    expect(path.contains(left), isFalse);
  });

  test('a waning gibbous is lit past the middle from the left', () {
    final path = lit(0.8, waxing: false);

    expect(path.contains(left), isTrue);
    expect(path.contains(middle), isTrue);
    expect(path.contains(right), isFalse);
  });

  test('the full moon is lit all over', () {
    final path = lit(1, waxing: true);

    expect(path.contains(left) && path.contains(right), isTrue);
  });

  test('the new moon is not lit at all', () {
    expect(lit(0, waxing: true).getBounds().isEmpty, isTrue);
  });
}
