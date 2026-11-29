import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/data/models/prayer_query.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/data/repos/prayer_timetable_cache_keys.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/timetable_context.dart';

import '../prayer_timetable_fakes.dart';

void main() {
  final query = PrayerQuery.of(cairoContext, timezone: 'Africa/Cairo');

  group('the query', () {
    test('rounds the coordinates to two decimals', () {
      expect(query.latitude, 30.04);
      expect(query.longitude, 31.24);
    });

    test('never names a location "-0.00"', () {
      expect(PrayerQuery.coordinatesKey(-0.001, 0.004), '0.00,0.00');
    });

    test('sends the rounded location, settings and zone', () {
      expect(query.toQuery(), {
        'lat': 30.04,
        'lng': 31.24,
        'method': 'Egyptian',
        'madhab': 'Shafi',
        'timezone': 'Africa/Cairo',
        'highLatitudeRule': null,
      });
    });

    test('refuses a method that could reshape the request', () {
      const context = TimetableContext(
        location: cairo,
        settings: TimetableSettings(method: 'Egyptian&x=1', madhab: 'Shafi'),
      );

      expect(() => PrayerQuery.of(context).toQuery(), throwsArgumentError);
    });

    test('refuses a latitude out of range', () {
      const context = TimetableContext(
        location: TimetableLocation(latitude: 91, longitude: 0, isSaved: true),
        settings: TimetableSettings.defaults,
      );

      expect(() => PrayerQuery.of(context).toQuery(), throwsArgumentError);
    });
  });

  group('cache keys', () {
    test('a day is named by location, zone, settings and date', () {
      expect(
        PrayerTimetableCacheKeys.day(query, DateTime(2026, 11, 8)),
        'prayer_timetable/day/30.04,31.24/Africa/Cairo/Egyptian/Shafi/default/'
        '2026-11-08',
      );
    });

    test('a month is named by its year and month', () {
      expect(
        PrayerTimetableCacheKeys.month(query, year: 2026, month: 3),
        'prayer_timetable/month/30.04,31.24/Africa/Cairo/Egyptian/Shafi/default/'
        '2026-03',
      );
    });

    test('a Ramadan is named by its year and the Ramadan picked', () {
      expect(
        PrayerTimetableCacheKeys.ramadan(query, year: 2030, hijriYear: 1452),
        endsWith('/2030/1452'),
      );
      expect(
        PrayerTimetableCacheKeys.ramadan(query, year: 2030),
        endsWith('/2030/first'),
      );
    });

    test('the settings change the key', () {
      final hanafi = PrayerQuery.of(
        const TimetableContext(
          location: cairo,
          settings: TimetableSettings(
            method: 'Egyptian',
            madhab: 'Hanafi',
            highLatitudeRule: 'recommended',
          ),
        ),
      );

      expect(hanafi.cacheSegment, '30.04,31.24/auto/Egyptian/Hanafi/recommended');
    });

    test('locations a few metres apart share a key', () {
      expect(
        PrayerTimetableCacheKeys.qibla(30.0444, 31.2357),
        PrayerTimetableCacheKeys.qibla(30.0401, 31.2399),
      );
      expect(
        PrayerTimetableCacheKeys.qibla(30.0444, 31.2357),
        'prayer_timetable/qibla/30.04,31.24',
      );
    });
  });
}
