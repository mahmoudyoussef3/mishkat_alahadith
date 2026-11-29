import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_client.dart';
import 'package:mishkat_almasabih/core/prayer/prayer_defaults.dart';
import 'package:mishkat_almasabih/core/prayer/prayer_location_store.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/device_timezone_datasource.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/data/datasources/timetable_location_local_datasource.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/data/datasources/prayer_timetable_remote_datasource.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/data/datasources/timetable_settings_local_datasource.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/data/models/prayer_query.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/data/repos/prayer_timetable_repo_impl.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/daily_prayer_times.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/monthly_timetable.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/prayer_methods_catalogue.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/qibla_direction.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/ramadan_timetable.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/timetable_context.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/networking/ummah_api/ummah_api_test_doubles.dart';
import '../prayer_timetable_fakes.dart';
import 'prayer_timetable_samples.dart';

/// Answers from the samples, or [error] when set; records each request.
class _FakeRemote extends PrayerTimetableRemoteDataSource {
  _FakeRemote() : super(UmmahApiClient(Dio(), FakeNetworkInfo()));

  Object? error;
  Object? descriptionsError;
  final List<String> calls = [];
  final List<PrayerQuery> queries = [];
  final List<({double latitude, double longitude})> qiblaAt = [];

  Future<Map<String, dynamic>> _answer(
    String call,
    Map<String, dynamic> Function() json,
  ) async {
    calls.add(call);
    final error = this.error;
    if (error != null) throw error;
    return json();
  }

  @override
  Future<Map<String, dynamic>> getPrayerTimes(
    PrayerQuery query, {
    required DateTime date,
  }) {
    queries.add(query);
    return _answer('day ${PrayerTimetableRemoteDataSource.formatDate(date)}', prayerTimesJson);
  }

  @override
  Future<Map<String, dynamic>> getMonth(
    PrayerQuery query, {
    required int year,
    required int month,
  }) {
    queries.add(query);
    return _answer('month $year-$month', prayerMonthJson);
  }

  @override
  Future<Map<String, dynamic>> getRamadan(
    PrayerQuery query, {
    required int year,
    int? hijriYear,
  }) {
    queries.add(query);
    return _answer('ramadan $year $hijriYear', ramadanJson);
  }

  @override
  Future<Map<String, dynamic>> getQibla({
    required double latitude,
    required double longitude,
  }) {
    qiblaAt.add((latitude: latitude, longitude: longitude));
    return _answer('qibla', qiblaJson);
  }

  @override
  Future<Map<String, dynamic>> getPrayerTimesMethods() =>
      _answer('methods', prayerTimesMethodsJson);

  @override
  Future<Map<String, dynamic>> getPrayerMethods() async {
    calls.add('descriptions');
    final error = descriptionsError ?? this.error;
    if (error != null) throw error;
    return prayerMethodsJson();
  }
}

void main() {
  late _FakeRemote remote;
  late InMemoryUmmahApiCache cache;
  late PrayerTimetableRepoImpl repo;
  String? deviceZone;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    remote = _FakeRemote();
    cache = InMemoryUmmahApiCache();
    deviceZone = 'Africa/Cairo';
    repo = PrayerTimetableRepoImpl(
      remote,
      inMemoryFetcher(cache: cache),
      TimetableLocationLocalDataSource(),
      TimetableSettingsLocalDataSource(),
      DeviceTimezoneDataSource(
        readZone: () async => deviceZone ?? (throw StateError('no zone')),
      ),
    );
  });

  group('today', () {
    test('reads the day asked for', () async {
      final result = await repo.getDay(cairoContext, DateTime(2026, 11, 28));

      final day = (result as ApiSuccess<DailyPrayerTimes>).data;
      expect(day.city?.name, 'Cairo');
      expect(remote.calls, ['day 2026-11-28']);
    });

    test('asks with the rounded location and the device zone', () async {
      await repo.getDay(cairoContext, DateTime(2026, 11, 28));

      final query = remote.queries.single;
      expect((query.latitude, query.longitude), (30.04, 31.24));
      expect(query.timezone, 'Africa/Cairo');
    });

    test('leaves the zone to the server when the device cannot tell', () async {
      deviceZone = null;

      await repo.getDay(cairoContext, DateTime(2026, 11, 28));

      expect(remote.queries.single.timezone, isNull);
    });

    test('asks the server even with a kept day (network first)', () async {
      await repo.getDay(cairoContext, DateTime(2026, 11, 28));
      await repo.getDay(cairoContext, DateTime(2026, 11, 28));

      expect(remote.calls, hasLength(2));
    });

    test('serves the kept day when offline', () async {
      await repo.getDay(cairoContext, DateTime(2026, 11, 28));
      remote.error = offlineError();

      final result = await repo.getDay(cairoContext, DateTime(2026, 11, 28));

      expect(result, isA<ApiSuccess<DailyPrayerTimes>>());
    });

    test('passes a refusal of the settings on', () async {
      remote.error = statusError(400);

      final result = await repo.getDay(cairoContext, DateTime(2026, 11, 28));

      expect(
        (result as ApiFailure<DailyPrayerTimes>).failure,
        isA<ServerFailure>().having((f) => f.statusCode, 'status', 400),
      );
    });
  });

  group('month', () {
    test('is kept and read from the device the second time', () async {
      await repo.getMonth(cairoContext, year: 2026, month: 11);
      final result = await repo.getMonth(cairoContext, year: 2026, month: 11);

      expect((result as ApiSuccess<MonthlyTimetable>).data.days, hasLength(2));
      expect(remote.calls, ['month 2026-11']);
    });

    test('is asked again for other settings', () async {
      const hanafi = TimetableContext(
        location: cairo,
        settings: TimetableSettings(method: 'Egyptian', madhab: 'Hanafi'),
      );

      await repo.getMonth(cairoContext, year: 2026, month: 11);
      await repo.getMonth(hanafi, year: 2026, month: 11);

      expect(remote.calls, hasLength(2));
    });

    test('fails offline when never kept', () async {
      remote.error = offlineError();

      final result = await repo.getMonth(cairoContext, year: 2026, month: 11);

      expect((result as ApiFailure).failure, isA<NetworkFailure>());
    });
  });

  test('a Ramadan is kept by year and the Ramadan picked', () async {
    await repo.getRamadan(cairoContext, year: 2027);
    await repo.getRamadan(cairoContext, year: 2027);
    final result = await repo.getRamadan(
      cairoContext,
      year: 2027,
      hijriYear: 1448,
    );

    expect(result, isA<ApiSuccess<RamadanTimetable>>());
    expect(remote.calls, ['ramadan 2027 null', 'ramadan 2027 1448']);
  });

  group('qibla', () {
    test('asks with the rounded location', () async {
      final result = await repo.getQibla(cairo);

      expect((result as ApiSuccess<QiblaDirection>).data.bearing, 136.1);
      expect(remote.qiblaAt.single, (latitude: 30.04, longitude: 31.24));
    });

    test('is shared by locations a few metres apart', () async {
      await repo.getQibla(cairo);
      await repo.getQibla(
        const TimetableLocation(
          latitude: 30.0401,
          longitude: 31.2399,
          isSaved: true,
        ),
      );

      expect(remote.calls, ['qibla']);
    });
  });

  group('methods', () {
    test('merge the descriptions in', () async {
      final result = await repo.getMethodsCatalogue();

      final catalogue = (result as ApiSuccess<PrayerMethodsCatalogue>).data;
      expect(catalogue.methodOf('Gulf'), isNotNull);
    });

    test('come without the descriptions when those fail', () async {
      remote.descriptionsError = statusError(500);

      final result = await repo.getMethodsCatalogue();

      final catalogue = (result as ApiSuccess<PrayerMethodsCatalogue>).data;
      expect(catalogue.methodOf('Egyptian'), isNotNull);
      expect(catalogue.methodOf('Gulf'), isNull);
    });

    test('fail when the methods list cannot be had', () async {
      remote.error = offlineError();

      final result = await repo.getMethodsCatalogue();

      expect(result, isA<ApiFailure<PrayerMethodsCatalogue>>());
      expect(remote.calls, ['methods']);
    });
  });

  group('location', () {
    test('is the saved one when there is one', () async {
      SharedPreferences.setMockInitialValues({
        PrayerLocationStore.key:
            '{"latitude":31.2,"longitude":29.92,"cityName":"الإسكندرية"}',
      });

      final result = await repo.getLocation();

      final location = (result as ApiSuccess<TimetableLocation>).data;
      expect(location.cityName, 'الإسكندرية');
      expect(location.isSaved, isTrue);
    });

    test('is the app default, marked unsaved, when none is saved', () async {
      final result = await repo.getLocation();

      final location = (result as ApiSuccess<TimetableLocation>).data;
      expect(location.latitude, PrayerDefaults.latitude);
      expect(location.isSaved, isFalse);
    });
  });

  test('settings read back what was saved', () async {
    const settings = TimetableSettings(
      method: 'UmmAlQura',
      madhab: 'Hanafi',
      highLatitudeRule: 'recommended',
    );

    await repo.saveSettings(settings);
    final result = await repo.getSettings();

    expect((result as ApiSuccess<TimetableSettings>).data, settings);
  });
}
