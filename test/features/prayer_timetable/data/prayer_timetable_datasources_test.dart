import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_client.dart';
import 'package:mishkat_almasabih/core/prayer/prayer_location_store.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/device_timezone_datasource.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/data/datasources/timetable_location_local_datasource.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/data/datasources/prayer_timetable_remote_datasource.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/data/datasources/timetable_settings_local_datasource.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/data/models/prayer_query.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/data/models/stored_timetable_settings_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/networking/ummah_api/ummah_api_test_doubles.dart';
import '../prayer_timetable_fakes.dart';

void main() {
  group('remote', () {
    // Requests that pass validation would reach this client; these never do.
    final remote = PrayerTimetableRemoteDataSource(
      UmmahApiClient(Dio(), FakeNetworkInfo(connected: false)),
    );
    final query = PrayerQuery.of(cairoContext);

    test('refuses a Ramadan year before the calendar covers', () {
      expect(remote.getRamadan(query, year: 1937), throwsArgumentError);
    });

    test('refuses a Ramadan year after the calendar covers', () {
      expect(remote.getRamadan(query, year: 2078), throwsArgumentError);
    });

    test('refuses a month out of 1..12', () {
      expect(remote.getMonth(query, year: 2026, month: 13), throwsArgumentError);
    });

    test('refuses a qibla longitude out of range', () {
      expect(
        remote.getQibla(latitude: 0, longitude: 181),
        throwsArgumentError,
      );
    });

    test('writes dates as the API reads them', () {
      expect(
        PrayerTimetableRemoteDataSource.formatDate(DateTime(2027, 2, 8)),
        '2027-02-08',
      );
    });
  });

  group('time zone', () {
    test('gives the device zone', () async {
      final source = DeviceTimezoneDataSource(readZone: () async => 'Africa/Cairo');

      expect(await source.currentTimezone(), 'Africa/Cairo');
    });

    test('gives none when the platform cannot tell', () async {
      final source = DeviceTimezoneDataSource(
        readZone: () async => throw PlatformException(code: 'unavailable'),
      );

      expect(await source.currentTimezone(), isNull);
    });

    test('gives none for an answer that is not a zone name', () async {
      final source = DeviceTimezoneDataSource(readZone: () async => 'Cairo?x=1');

      expect(await source.currentTimezone(), isNull);
    });
  });

  group('saved location', () {
    test('reads what the prayer-times screen saved', () async {
      SharedPreferences.setMockInitialValues({
        PrayerLocationStore.key:
            '{"latitude":21.42,"longitude":39.83,"cityName":"مكة"}',
      });

      final saved = await TimetableLocationLocalDataSource().read();

      expect(saved?.latitude, 21.42);
      expect(saved?.cityName, 'مكة');
    });

    test('reads nothing when none is saved', () async {
      SharedPreferences.setMockInitialValues({});

      expect(await TimetableLocationLocalDataSource().read(), isNull);
    });
  });

  group('settings', () {
    test('are kept under keys of their own', () async {
      SharedPreferences.setMockInitialValues({});
      final source = TimetableSettingsLocalDataSource();

      await source.save(
        const StoredTimetableSettingsModel(
          method: 'UmmAlQura',
          madhab: 'Hanafi',
          highLatitudeRule: 'recommended',
        ),
      );

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('prayer_timetable_method'), 'UmmAlQura');
      expect(prefs.getString('prayer_timetable_madhab'), 'Hanafi');
      expect(
        prefs.getString('prayer_timetable_high_latitude_rule'),
        'recommended',
      );
    });

    test('a cleared high-latitude rule is removed', () async {
      SharedPreferences.setMockInitialValues({
        TimetableSettingsLocalDataSource.highLatitudeRuleKey: 'recommended',
      });
      final source = TimetableSettingsLocalDataSource();

      await source.save(
        const StoredTimetableSettingsModel(method: 'Egyptian', madhab: 'Shafi'),
      );

      expect((await source.read()).highLatitudeRule, isNull);
    });
  });
}
