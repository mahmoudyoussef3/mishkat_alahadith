import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/data/mappers/islamic_calendar_mappers.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/data/models/calendar_date_models.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/data/models/hijri_months_models.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/data/models/islamic_events_model.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/data/models/moon_models.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/entities/moon.dart';

import '../islamic_calendar_fakes.dart';

void main() {
  group('date conversion', () {
    test('reads both calendars of /today-hijri', () {
      final today = DateConversionModel.fromJson(todayJson()).toEntity();

      expect(today.gregorian, DateTime.utc(2026, 11, 28));
      expect(today.hijri.year, 1448);
      expect(today.hijri.month, 6);
      expect(today.hijri.day, 18);
      expect(today.hijri.monthNameArabic, 'جُمَادَىٰ الثَّانِيَة');
      expect(today.hijri.daysInMonth, 29);
      expect(today.hijri.formatted, '18 Jumada al-thani 1448 AH');
    });

    test('reads /gregorian-date, Hijri first', () {
      final conversion =
          DateConversionModel.fromJson(gregorianDateJson()).toEntity();

      expect(conversion.gregorian, DateTime.utc(2027, 2, 8));
      expect(conversion.hijri.month, 9);
    });

    test('refuses a Hijri day that cannot exist', () {
      final json = todayJson();
      (json['hijri'] as Map<String, dynamic>)['day'] = 31;

      expect(
        () => DateConversionModel.fromJson(json),
        throwsA(isA<FormatException>()),
      );
    });

    test('refuses an answer without its Gregorian day', () {
      final json = todayJson()..remove('gregorian');

      expect(
        () => DateConversionModel.fromJson(json),
        throwsA(isA<FormatException>()),
      );
    });

    test('reads the moon service spelling of the Hijri fields', () {
      final conversion =
          AstronomicalConversionModel.fromJson(moonGregorianJson()).toEntity();

      expect(conversion.hijri.monthNameArabic, 'رَجَب');
      expect(conversion.hijri.formatted, '1 Rajab 1448 AH');
      expect(conversion.isSacredMonth, isTrue);
      expect(conversion.monthNote, 'One of the four sacred months.');
      expect(conversion.gregorian, DateTime.utc(2026, 12, 10));
    });

    test('a null month note reads as none', () {
      final conversion =
          AstronomicalConversionModel.fromJson(moonHijriJson()).toEntity();

      expect(conversion.monthNote, isNull);
      expect(conversion.isSacredMonth, isFalse);
    });
  });

  group('months', () {
    test('reads /islamic-months', () {
      final months =
          IslamicMonthsModel.fromJson(islamicMonthsJson()).toEntity();

      expect(months, hasLength(2));
      expect(months.first.nameArabic, 'مُحَرَّم');
      expect(months.first.significance, contains('sacred'));
    });

    test('reads /moon/months with each month length', () {
      final year = HijriYearCalendarModel.fromJson(moonMonthsJson()).toEntity();

      expect(year.hijriYear, 1448);
      expect(year.totalDays, 355);
      expect(year.months.map((m) => m.days), [29, 30]);
      expect(year.months.first.isSacred, isTrue);
      expect(year.months.last.note, isNull);
    });

    test('sums the year when the total is missing', () {
      final json = moonMonthsJson()..remove('total_days');

      final year = HijriYearCalendarModel.fromJson(json).toEntity();

      expect(year.totalDays, 59);
    });

    test('refuses a month that is neither 29 nor 30 days', () {
      final json = moonMonthsJson();
      ((json['months'] as List).first as Map<String, dynamic>)['days'] = 31;

      expect(
        () => HijriYearCalendarModel.fromJson(json),
        throwsA(isA<FormatException>()),
      );
    });
  });

  group('events', () {
    test('reads today, the next event and every event', () {
      final events = IslamicEventsModel.fromJson(eventsJson()).toEntity();

      expect(events.today.hijri.day, 18);
      expect(events.next?.name, "Isra and Mi'raj");
      expect(events.next?.month, 7);
      expect(events.next?.day, 27);
      expect(events.events, hasLength(3));
      expect(events.events.last.description, 'Festival of Sacrifice');
    });

    test('has no next event when the answer has none', () {
      final json = eventsJson()..remove('next_event');

      expect(IslamicEventsModel.fromJson(json).toEntity().next, isNull);
    });
  });

  group('moon', () {
    test('reads /moon, the illumination sent as a string', () {
      final moon = MoonSnapshotModel.fromJson(moonJson()).toEntity();

      expect(moon.phase, MoonPhase.waningGibbous);
      expect(moon.illuminationPct, 84.7);
      expect(moon.ageDays, 18.67);
      expect(moon.crescentVisibility, CrescentVisibility.waning);
      expect(moon.isSacredMonth, isFalse);
      expect(moon.hijri.monthNameArabic, 'جُمَادَى الثَّانِيَة');
      expect(moon.nextNewMoonAt, DateTime.utc(2026, 12, 9, 0, 51, 45, 770));
      expect(moon.disclaimer, 'Astronomical calculation only.');
    });

    test('falls back to the new moon dates without the UTC instants', () {
      final json = moonJson();
      (json['moon'] as Map<String, dynamic>)
        ..remove('next_new_moon_utc')
        ..remove('last_new_moon_utc');

      final moon = MoonSnapshotModel.fromJson(json).toEntity();

      expect(moon.nextNewMoonAt, DateTime.utc(2026, 12, 9));
    });

    test('reads /moon/phases with the conjunction in UTC', () {
      final newMoons = NewMoonsModel.fromJson(moonPhasesJson()).toEntity();

      expect(newMoons, hasLength(2));
      expect(newMoons.first.lunation, 333);
      expect(newMoons.first.conjunctionUtc, DateTime.utc(2026, 12, 9, 0, 51));
      expect(newMoons.first.expectedCrescent, DateTime.utc(2026, 12, 10));
      expect(newMoons.first.startingMonth, 7);
      expect(newMoons.first.startingMonthName, 'Rajab');
    });

    test('a crescent after Dhu al-Hijjah starts Muharram of the next year', () {
      final newMoons = NewMoonsModel.fromJson(moonPhasesJson()).toEntity();

      expect(newMoons.last.startingMonth, 1);
      expect(newMoons.last.startingHijriYear, 1449);
    });
  });
}
