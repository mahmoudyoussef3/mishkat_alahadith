import 'dart:developer';

import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_fetcher.dart';
import 'package:mishkat_almasabih/core/prayer/prayer_defaults.dart';

import '../../domain/entities/daily_prayer_times.dart';
import '../../domain/entities/monthly_timetable.dart';
import '../../domain/entities/prayer_methods_catalogue.dart';
import '../../domain/entities/qibla_direction.dart';
import '../../domain/entities/ramadan_timetable.dart';
import '../../domain/entities/timetable_context.dart';
import '../../domain/repos/prayer_timetable_repo.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/device_timezone_datasource.dart';
import '../datasources/timetable_location_local_datasource.dart';
import '../datasources/prayer_timetable_remote_datasource.dart';
import '../datasources/timetable_settings_local_datasource.dart';
import '../mappers/daily_prayer_times_mapper.dart';
import '../mappers/monthly_timetable_mapper.dart';
import '../mappers/prayer_methods_mapper.dart';
import '../mappers/qibla_mapper.dart';
import '../mappers/ramadan_timetable_mapper.dart';
import '../mappers/saved_prayer_location_mapper.dart';
import '../mappers/timetable_settings_mapper.dart';
import '../models/daily_prayer_times_model.dart';
import '../models/monthly_timetable_model.dart';
import '../models/prayer_methods_models.dart';
import '../models/prayer_query.dart';
import '../models/qibla_model.dart';
import '../models/ramadan_timetable_model.dart';
import 'prayer_timetable_cache_keys.dart';

class PrayerTimetableRepoImpl implements PrayerTimetableRepo {
  /// The method list and descriptions change rarely.
  static const Duration methodsMaxAge = Duration(days: 30);

  /// Month and Ramadan tables are fixed once calculated; a week keeps them
  /// in step with any correction on the server.
  static const Duration timetableMaxAge = Duration(days: 7);

  /// The bearing to the Kaaba from a place never changes.
  static const Duration qiblaMaxAge = Duration(days: 365);

  static const TimetableLocation defaultLocation = TimetableLocation(
    latitude: PrayerDefaults.latitude,
    longitude: PrayerDefaults.longitude,
    cityName: PrayerDefaults.cityName,
    isSaved: false,
  );

  final PrayerTimetableRemoteDataSource _remote;
  final UmmahApiFetcher _fetcher;
  final TimetableLocationLocalDataSource _location;
  final TimetableSettingsLocalDataSource _settings;
  final DeviceTimezoneDataSource _timezone;

  PrayerTimetableRepoImpl(
    this._remote,
    this._fetcher,
    this._location,
    this._settings,
    this._timezone,
  );

  @override
  Future<ApiResult<TimetableLocation>> getLocation() async {
    try {
      final saved = await _location.read();
      return ApiResult.success(saved?.toEntity() ?? defaultLocation);
    } catch (error, stackTrace) {
      // The screen says the default location is in use, so the user can
      // set theirs; nothing is hidden.
      log('Saved prayer location unreadable', error: error, stackTrace: stackTrace);
      return const ApiResult.success(defaultLocation);
    }
  }

  @override
  Future<ApiResult<TimetableSettings>> getSettings() async {
    try {
      final stored = await _settings.read();
      return ApiResult.success(stored.toEntity());
    } catch (error, stackTrace) {
      log('Timetable settings unreadable', error: error, stackTrace: stackTrace);
      return const ApiResult.failure(CacheFailure());
    }
  }

  @override
  Future<ApiResult<TimetableSettings>> saveSettings(
    TimetableSettings settings,
  ) async {
    try {
      await _settings.save(settings.toModel());
      return ApiResult.success(settings);
    } catch (error, stackTrace) {
      log('Timetable settings not saved', error: error, stackTrace: stackTrace);
      return const ApiResult.failure(CacheFailure());
    }
  }

  @override
  Future<ApiResult<DailyPrayerTimes>> getDay(
    TimetableContext context,
    DateTime date,
  ) async {
    final query = await _query(context);
    return _fetcher.fetch(
      cacheKey: PrayerTimetableCacheKeys.day(query, date),
      request: () => _remote.getPrayerTimes(query, date: date),
      parse: (json) => DailyPrayerTimesModel.fromJson(json).toEntity(),
      policy: UmmahCachePolicy.networkFirst,
    );
  }

  @override
  Future<ApiResult<MonthlyTimetable>> getMonth(
    TimetableContext context, {
    required int year,
    required int month,
  }) async {
    final query = await _query(context);
    return _fetcher.fetch(
      cacheKey: PrayerTimetableCacheKeys.month(query, year: year, month: month),
      request: () => _remote.getMonth(query, year: year, month: month),
      parse: (json) => MonthlyTimetableModel.fromJson(json).toEntity(),
      maxAge: timetableMaxAge,
    );
  }

  @override
  Future<ApiResult<RamadanTimetable>> getRamadan(
    TimetableContext context, {
    required int year,
    int? hijriYear,
  }) async {
    final query = await _query(context);
    return _fetcher.fetch(
      cacheKey: PrayerTimetableCacheKeys.ramadan(
        query,
        year: year,
        hijriYear: hijriYear,
      ),
      request:
          () => _remote.getRamadan(query, year: year, hijriYear: hijriYear),
      parse: (json) => RamadanTimetableModel.fromJson(json).toEntity(),
      maxAge: timetableMaxAge,
    );
  }

  @override
  Future<ApiResult<QiblaDirection>> getQibla(TimetableLocation location) {
    final latitude = PrayerQuery.roundCoordinate(location.latitude);
    final longitude = PrayerQuery.roundCoordinate(location.longitude);
    return _fetcher.fetch(
      cacheKey: PrayerTimetableCacheKeys.qibla(latitude, longitude),
      request: () => _remote.getQibla(latitude: latitude, longitude: longitude),
      parse: (json) => QiblaModel.fromJson(json).toEntity(),
      maxAge: qiblaMaxAge,
    );
  }

  /// The methods list is required; the descriptions only fill it in, so
  /// the catalogue is given without them when they cannot be had.
  @override
  Future<ApiResult<PrayerMethodsCatalogue>> getMethodsCatalogue() async {
    final methods = await _fetcher.fetch(
      cacheKey: PrayerTimetableCacheKeys.methods,
      request: _remote.getPrayerTimesMethods,
      parse: PrayerTimesMethodsModel.fromJson,
      maxAge: methodsMaxAge,
    );
    final PrayerTimesMethodsModel model;
    switch (methods) {
      case ApiFailure(:final failure):
        return ApiResult.failure(failure);
      case ApiSuccess(:final data):
        model = data;
    }
    final descriptions = await _fetcher.fetch(
      cacheKey: PrayerTimetableCacheKeys.methodDescriptions,
      request: _remote.getPrayerMethods,
      parse: PrayerMethodDescriptionsModel.fromJson,
      maxAge: methodsMaxAge,
    );
    return ApiResult.success(
      model.toEntity(
        descriptions: switch (descriptions) {
          ApiSuccess(:final data) => data,
          ApiFailure() => null,
        },
      ),
    );
  }

  Future<PrayerQuery> _query(TimetableContext context) async =>
      PrayerQuery.of(context, timezone: await _timezone.currentTimezone());
}
