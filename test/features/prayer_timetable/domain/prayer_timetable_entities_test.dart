import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/prayer_slot.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/qibla_direction.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/ramadan_timetable.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/timetable_context.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/usecases/get_monthly_timetable_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/usecases/get_timetable_context_use_case.dart';

import '../prayer_timetable_fakes.dart';

void main() {
  group('compass point', () {
    test('maps each bearing to the nearest of eight points', () {
      expect(CompassPoint.fromBearing(0), CompassPoint.north);
      expect(CompassPoint.fromBearing(22.4), CompassPoint.north);
      expect(CompassPoint.fromBearing(22.5), CompassPoint.northEast);
      expect(CompassPoint.fromBearing(90), CompassPoint.east);
      expect(CompassPoint.fromBearing(136.1), CompassPoint.southEast);
      expect(CompassPoint.fromBearing(180), CompassPoint.south);
      expect(CompassPoint.fromBearing(243.99), CompassPoint.southWest);
      expect(CompassPoint.fromBearing(266.6), CompassPoint.west);
      expect(CompassPoint.fromBearing(293.02), CompassPoint.northWest);
      expect(CompassPoint.fromBearing(350), CompassPoint.north);
    });

    test('takes any angle modulo a full turn', () {
      expect(CompassPoint.fromBearing(-45), CompassPoint.northWest);
      expect(CompassPoint.fromBearing(450), CompassPoint.east);
    });
  });

  test('a clock reads only HH:MM', () {
    expect(PrayerClock.tryParse('04:59'), const PrayerClock(4, 59));
    expect(PrayerClock.tryParse('24:00'), isNull);
    expect(PrayerClock.tryParse('4.59'), isNull);
  });

  group('Ramadan', () {
    final ramadan = ramadanOf(
      year: 2027,
      hijriYear: 1448,
      start: DateTime(2027, 2, 8),
    );

    test('groups its days by third in order', () {
      final thirds = ramadan.daysByThird;

      expect(thirds.keys, RamadanThird.values);
      expect(thirds[RamadanThird.mercy], hasLength(10));
      expect(thirds[RamadanThird.salvation]!.first.day, 21);
      expect(thirds[RamadanThird.salvation], hasLength(9));
    });

    test('finds the day a date falls on', () {
      expect(ramadan.dayOn(DateTime(2027, 2, 10, 15))?.day, 3);
      expect(ramadan.dayOn(DateTime(2027, 3, 9)), isNull);
    });

    test('counts the days until it begins', () {
      expect(ramadan.daysUntilStart(DateTime(2027, 2, 1, 23)), 7);
      expect(ramadan.hasEndedBy(DateTime(2027, 3, 8)), isFalse);
      expect(ramadan.hasEndedBy(DateTime(2027, 3, 9)), isTrue);
    });
  });

  test('a month finds today\'s row', () {
    final month = monthOf(2026, 11);

    expect(month.indexOf(DateTime(2026, 11, 28, 13)), 27);
    expect(month.indexOf(DateTime(2026, 12, 1)), isNull);
  });

  group('context', () {
    test('joins the location and the settings', () async {
      final repo = FakePrayerTimetableRepo()
        ..settings = const TimetableSettings(method: 'UmmAlQura', madhab: 'Hanafi');

      final result = await GetTimetableContextUseCase(repo)();

      final context = (result as ApiSuccess<TimetableContext>).data;
      expect(context.location, cairo);
      expect(context.settings.method, 'UmmAlQura');
    });

    test('falls back to the default settings when they cannot be read', () async {
      final repo = FakePrayerTimetableRepo()..failSettingsRead = true;

      final result = await GetTimetableContextUseCase(repo)();

      expect(
        (result as ApiSuccess<TimetableContext>).data.settings,
        TimetableSettings.defaults,
      );
    });
  });

  test('a month past December is carried into the next year', () async {
    final repo = FakePrayerTimetableRepo();

    await GetMonthlyTimetableUseCase(repo)(cairoContext, year: 2026, month: 13);

    expect(repo.monthRequests.single, (2027, 1));
  });
}
