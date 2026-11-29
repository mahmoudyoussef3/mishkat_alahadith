import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/entities/calendar_range.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/entities/hijri_date.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/entities/moon.dart';

import '../islamic_calendar_fakes.dart';

void main() {
  group('moon', () {
    test('a waxing phase lights the growing side', () {
      expect(moonSnapshot(phase: MoonPhase.waxingCrescent).isWaxing, isTrue);
    });

    test('a waning phase lights the shrinking side', () {
      expect(moonSnapshot(phase: MoonPhase.lastQuarter).isWaxing, isFalse);
    });

    test('at the new moon the age decides', () {
      expect(
        moonSnapshot(phase: MoonPhase.newMoon, ageDays: 0.5).isWaxing,
        isTrue,
      );
      expect(
        moonSnapshot(phase: MoonPhase.newMoon, ageDays: 29.4).isWaxing,
        isFalse,
      );
    });

    test('the lit fraction is the illumination over a hundred', () {
      expect(moonSnapshot(illuminationPct: 84.7).illuminatedFraction, 0.847);
    });

    test('the lit fraction never leaves 0 to 1', () {
      expect(moonSnapshot(illuminationPct: 120).illuminatedFraction, 1);
    });
  });

  group('new moon', () {
    test('the crescent month is in the conjunction year', () {
      expect(newMoon().startingHijriYear, 1448);
    });

    test('Muharram after Dhu al-Hijjah is in the next year', () {
      final moon = NewMoon(
        lunation: 339,
        conjunctionUtc: DateTime.utc(2027, 6, 4),
        hijri: const HijriDate(year: 1448, month: 12, day: 29),
        startingMonth: 1,
      );

      expect(moon.startingHijriYear, 1449);
    });
  });

  group('range', () {
    test('covers its first and last day', () {
      expect(
        IslamicCalendarRange.coversGregorian(DateTime(1937, 3, 14)),
        isTrue,
      );
      expect(
        IslamicCalendarRange.coversGregorian(DateTime(2077, 11, 16)),
        isTrue,
      );
    });

    test('does not cover the day after its last', () {
      expect(
        IslamicCalendarRange.coversGregorian(DateTime(2077, 11, 17)),
        isFalse,
      );
    });

    test('holds a day to the span it covers', () {
      expect(
        IslamicCalendarRange.clampGregorian(DateTime(1900, 1, 1)),
        DateTime.utc(1937, 3, 14),
      );
    });
  });

  test('a Hijri day is before a later day of its year', () {
    expect(today1448.isBefore(month: 6, day: 19), isTrue);
    expect(today1448.isBefore(month: 6, day: 18), isFalse);
  });
}
