import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/data/mappers/daily_prayer_times_mapper.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/data/mappers/monthly_timetable_mapper.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/data/mappers/prayer_methods_mapper.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/data/mappers/qibla_mapper.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/data/mappers/ramadan_timetable_mapper.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/data/mappers/saved_prayer_location_mapper.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/data/mappers/timetable_settings_mapper.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/data/models/daily_prayer_times_model.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/data/models/monthly_timetable_model.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/data/models/prayer_methods_models.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/data/models/qibla_model.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/data/models/ramadan_timetable_model.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/data/models/saved_prayer_location_model.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/data/models/stored_timetable_settings_model.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/prayer_methods_catalogue.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/prayer_slot.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/qibla_direction.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/ramadan_timetable.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/timetable_context.dart';

import 'prayer_timetable_samples.dart';

void main() {
  group('today', () {
    test('reads the seven times with their instants', () {
      final day = DailyPrayerTimesModel.fromJson(prayerTimesJson()).toEntity();

      expect(day.date, DateTime(2026, 11, 28));
      expect(day.times.map((time) => time.slot), PrayerSlot.values);
      expect(day.timeOf(PrayerSlot.fajr)?.clock, const PrayerClock(4, 59));
      expect(
        day.timeOf(PrayerSlot.isha)?.at,
        DateTime.utc(2026, 11, 28, 16, 17),
      );
    });

    test('reads the nearest town', () {
      final day = DailyPrayerTimesModel.fromJson(prayerTimesJson()).toEntity();

      expect(day.city?.name, 'Cairo');
      expect(day.city?.countryCode, 'EG');
    });

    test('reads a missing town as none', () {
      final json = prayerTimesJson()..['location'] = {'city': null};

      final day = DailyPrayerTimesModel.fromJson(json).toEntity();

      expect(day.city, isNull);
    });

    test('leaves out a missing imsak', () {
      final json = prayerTimesJson();
      (json['prayer_times'] as Map).remove('imsak');

      final day = DailyPrayerTimesModel.fromJson(json).toEntity();

      expect(day.timeOf(PrayerSlot.imsak), isNull);
    });

    test('refuses an answer without fajr', () {
      final json = prayerTimesJson();
      (json['prayer_times'] as Map).remove('fajr');

      expect(
        () => DailyPrayerTimesModel.fromJson(json).toEntity(),
        throwsFormatException,
      );
    });
  });

  test('a month reads every day with its times', () {
    final month = MonthlyTimetableModel.fromJson(prayerMonthJson()).toEntity();

    expect((month.year, month.month), (2026, 11));
    expect(month.days, hasLength(2));
    expect(month.days[1].date, DateTime(2026, 11, 2));
    expect(month.days[1][PrayerSlot.sunrise], const PrayerClock(6, 10));
  });

  group('Ramadan', () {
    test('reads its span and days', () {
      final ramadan = RamadanTimetableModel.fromJson(ramadanJson()).toEntity();

      expect(ramadan.hijriYear, 1448);
      expect(ramadan.start, DateTime(2027, 2, 8));
      expect(ramadan.end, DateTime(2027, 3, 8));
      expect(ramadan.ramadansInYear.single.start, DateTime(2027, 2, 8));
      expect(ramadan.days.first.suhoorEnds, const PrayerClock(5, 13));
      expect(ramadan.days.first.iftar, const PrayerClock(17, 38));
    });

    test('maps the three thirds the server names', () {
      final ramadan = RamadanTimetableModel.fromJson(ramadanJson()).toEntity();

      expect(ramadan.days.map((day) => day.third), [
        RamadanThird.mercy,
        RamadanThird.forgiveness,
        RamadanThird.salvation,
      ]);
    });

    test('maps an unknown third label by the day', () {
      expect(ramadanThirdOf('', day: 3), RamadanThird.mercy);
      expect(ramadanThirdOf('?', day: 15), RamadanThird.forgiveness);
      expect(ramadanThirdOf('?', day: 30), RamadanThird.salvation);
    });
  });

  test('the qibla reads bearing, distance and note', () {
    final qibla = QiblaModel.fromJson(qiblaJson()).toEntity();

    expect(qibla.bearing, 136.1);
    expect(qibla.point, CompassPoint.southEast);
    expect(qibla.distanceKm, 1287.24);
    expect(qibla.note, startsWith('Bearing is calculated as true north'));
  });

  group('methods catalogue', () {
    PrayerMethodsCatalogue read({bool withDescriptions = true}) {
      final model = PrayerTimesMethodsModel.fromJson(prayerTimesMethodsJson());
      final descriptions =
          withDescriptions
              ? PrayerMethodDescriptionsModel.fromJson(prayerMethodsJson())
              : null;
      return model.toEntity(descriptions: descriptions);
    }

    test('offers the madhab entries as madhabs, not methods', () {
      final catalogue = read();

      expect(catalogue.methodOf('Hanafi'), isNull);
      expect(catalogue.madhabs.map((madhab) => madhab.key), ['Shafi', 'Hanafi']);
      expect(
        catalogue.madhabs[1].asrRule,
        'Shadow length = 2x object length',
      );
    });

    test('fills what the methods list leaves out from the descriptions', () {
      final catalogue = read();

      expect(
        catalogue.methodOf('UmmAlQura')?.ishaDescription,
        '90 minutes after Maghrib (120 minutes during Ramadan)',
      );
      expect(catalogue.madhabs.first.asrRule, 'Shadow length = 1x object length');
    });

    test('adds a method only the descriptions list', () {
      final catalogue = read();

      expect(catalogue.methods.map((method) => method.key), [
        'Egyptian',
        'UmmAlQura',
        'Gulf',
      ]);
    });

    test('keeps aliases and the high-latitude note', () {
      final catalogue = read(withDescriptions: false);

      expect(catalogue.methodOf('UmmAlQura')?.aliases, ['makkah', 'mecca']);
      expect(catalogue.highLatitudeRules.options, contains('recommended'));
      expect(catalogue.highLatitudeRules.note, contains('48°'));
    });
  });

  group('saved location', () {
    test('reads the coordinates and city the app saved', () {
      final model = SavedPrayerLocationModel.tryFromJson({
        'latitude': 21.42,
        'longitude': 39.83,
        'cityName': 'مكة المكرمة',
        'timezone': '+3.0',
      });

      final location = model!.toEntity();

      expect(location.latitude, 21.42);
      expect(location.cityName, 'مكة المكرمة');
      expect(location.isSaved, isTrue);
    });

    test('refuses coordinates out of range', () {
      expect(
        SavedPrayerLocationModel.tryFromJson({'latitude': 120, 'longitude': 0}),
        isNull,
      );
    });

    test('reads a blank city name as none', () {
      final model = SavedPrayerLocationModel.tryFromJson({
        'latitude': 1,
        'longitude': 2,
        'cityName': '  ',
      });

      expect(model!.toEntity().cityName, isNull);
    });
  });

  group('stored settings', () {
    test('fall back to Egyptian and Shafi when none are kept', () {
      expect(
        const StoredTimetableSettingsModel().toEntity(),
        TimetableSettings.defaults,
      );
    });

    test('drop a kept value unsafe to send', () {
      const stored = StoredTimetableSettingsModel(
        method: 'UmmAlQura',
        madhab: 'Hanafi&x=1',
        highLatitudeRule: 'recommended',
      );

      expect(
        stored.toEntity(),
        const TimetableSettings(
          method: 'UmmAlQura',
          madhab: 'Shafi',
          highLatitudeRule: 'recommended',
        ),
      );
    });
  });
}
