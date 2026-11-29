import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/daily_prayer_times.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/monthly_timetable.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/prayer_methods_catalogue.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/prayer_slot.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/qibla_direction.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/ramadan_timetable.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/timetable_context.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/repos/prayer_timetable_repo.dart';

const TimetableLocation cairo = TimetableLocation(
  latitude: 30.0444,
  longitude: 31.2357,
  cityName: 'القاهرة',
  isSaved: true,
);

const TimetableLocation alexandria = TimetableLocation(
  latitude: 31.2001,
  longitude: 29.9187,
  cityName: 'الإسكندرية',
  isSaved: true,
);

const TimetableContext cairoContext = TimetableContext(
  location: cairo,
  settings: TimetableSettings.defaults,
);

/// Cairo's times on 2026-11-28 (the sample), on [date], in device time.
DailyPrayerTimes dayOn(
  DateTime date, {
  Map<PrayerSlot, (int, int)> overrides = const {},
}) {
  const clocks = {
    PrayerSlot.imsak: (4, 49),
    PrayerSlot.fajr: (4, 59),
    PrayerSlot.sunrise: (6, 31),
    PrayerSlot.dhuhr: (11, 44),
    PrayerSlot.asr: (14, 35),
    PrayerSlot.maghrib: (16, 55),
    PrayerSlot.isha: (18, 17),
  };
  return DailyPrayerTimes(
    date: DateTime(date.year, date.month, date.day),
    timezone: 'Africa/Cairo',
    city: const NearestCity(name: 'Cairo', countryCode: 'EG'),
    method: 'Egyptian',
    madhab: 'Shafi',
    highLatitudeRule: 'MiddleOfTheNight (default)',
    times: [
      for (final slot in PrayerSlot.values)
        if ((overrides[slot] ?? clocks[slot]!) case (final hour, final minute))
          PrayerTime(
            slot: slot,
            clock: PrayerClock(hour, minute),
            at: DateTime(date.year, date.month, date.day, hour, minute),
          ),
    ],
  );
}

MonthlyTimetable monthOf(int year, int month) {
  final days = DateTime(year, month + 1, 0).day;
  return MonthlyTimetable(
    year: year,
    month: month,
    timezone: 'Africa/Cairo',
    days: [
      for (var day = 1; day <= days; day++)
        TimetableDay(
          date: DateTime(year, month, day),
          times: const {
            PrayerSlot.fajr: PrayerClock(4, 59),
            PrayerSlot.isha: PrayerClock(18, 17),
          },
        ),
    ],
  );
}

/// A Ramadan of [length] days from [start]; [occurrences] defaults to just
/// this one.
RamadanTimetable ramadanOf({
  required int year,
  required int hijriYear,
  required DateTime start,
  int length = 29,
  List<RamadanOccurrence>? occurrences,
}) {
  const clock = PrayerClock(5, 0);
  return RamadanTimetable(
    year: year,
    hijriYear: hijriYear,
    ramadansInYear:
        occurrences ??
        [RamadanOccurrence(hijriYear: hijriYear, start: start)],
    start: start,
    end: DateTime(start.year, start.month, start.day + length - 1),
    days: [
      for (var day = 1; day <= length; day++)
        RamadanDay(
          day: day,
          date: DateTime(start.year, start.month, start.day + day - 1),
          hijriDate: '$day Ramadan $hijriYear',
          third: switch (day) {
            <= 10 => RamadanThird.mercy,
            <= 20 => RamadanThird.forgiveness,
            _ => RamadanThird.salvation,
          },
          suhoorEnds: clock,
          fajr: clock,
          sunrise: clock,
          dhuhr: clock,
          asr: clock,
          iftar: clock,
          maghrib: clock,
          isha: clock,
        ),
    ],
  );
}

const QiblaDirection cairoQibla = QiblaDirection(
  bearing: 136.1,
  compassBearing: 'SE',
  distanceKm: 1287.24,
  distanceMiles: 799.86,
  kaabaLatitude: 21.4225,
  kaabaLongitude: 39.8262,
  note: 'Bearing is calculated as true north.',
);

const PrayerMethodsCatalogue sampleCatalogue = PrayerMethodsCatalogue(
  defaultMethod: 'MuslimWorldLeague',
  defaultMadhab: 'Shafi',
  methods: [
    CalculationMethod(
      key: 'Egyptian',
      name: 'Egyptian General Authority of Survey',
      description: 'Used in Egypt',
      fajrAngle: '19.5°',
      ishaAngle: '17.5°',
      aliases: ['egypt'],
    ),
    CalculationMethod(
      key: 'UmmAlQura',
      name: 'Umm Al-Qura University, Makkah',
      description: 'Used in Saudi Arabia',
      fajrAngle: '18.5°',
    ),
  ],
  madhabs: [MadhabOption(key: 'Shafi'), MadhabOption(key: 'Hanafi')],
  highLatitudeRules: HighLatitudeRules(
    defaultRule: 'MiddleOfTheNight',
    options: ['recommended', 'MiddleOfNight'],
    note: 'Locations above ~48°…',
  ),
);

/// A repository whose every answer the test can set, recording what was
/// asked of it.
class FakePrayerTimetableRepo implements PrayerTimetableRepo {
  TimetableLocation location = cairo;
  TimetableSettings settings = TimetableSettings.defaults;
  bool failSettingsRead = false;
  bool failSettingsSave = false;

  Future<ApiResult<DailyPrayerTimes>> Function(DateTime date) day =
      (date) async => ApiResult.success(dayOn(date));
  Future<ApiResult<MonthlyTimetable>> Function(int year, int month) month =
      (year, month) async => ApiResult.success(monthOf(year, month));
  Future<ApiResult<RamadanTimetable>> Function(int year, int? hijriYear)
  ramadan =
      (year, hijriYear) async =>
          const ApiResult.failure(ServerFailure(FailureMessages.server, 400));
  ApiResult<QiblaDirection> qibla = const ApiResult.success(cairoQibla);
  ApiResult<PrayerMethodsCatalogue> catalogue = const ApiResult.success(
    sampleCatalogue,
  );

  final List<DateTime> dayRequests = [];
  final List<(int, int)> monthRequests = [];
  final List<(int, int?)> ramadanRequests = [];
  final List<TimetableContext> contexts = [];
  final List<TimetableLocation> qiblaRequests = [];

  @override
  Future<ApiResult<TimetableLocation>> getLocation() async =>
      ApiResult.success(location);

  @override
  Future<ApiResult<TimetableSettings>> getSettings() async =>
      failSettingsRead
          ? const ApiResult.failure(CacheFailure())
          : ApiResult.success(settings);

  @override
  Future<ApiResult<TimetableSettings>> saveSettings(
    TimetableSettings settings,
  ) async {
    if (failSettingsSave) return const ApiResult.failure(CacheFailure());
    this.settings = settings;
    return ApiResult.success(settings);
  }

  @override
  Future<ApiResult<DailyPrayerTimes>> getDay(
    TimetableContext context,
    DateTime date,
  ) {
    contexts.add(context);
    dayRequests.add(date);
    return day(date);
  }

  @override
  Future<ApiResult<MonthlyTimetable>> getMonth(
    TimetableContext context, {
    required int year,
    required int month,
  }) {
    contexts.add(context);
    monthRequests.add((year, month));
    return this.month(year, month);
  }

  @override
  Future<ApiResult<RamadanTimetable>> getRamadan(
    TimetableContext context, {
    required int year,
    int? hijriYear,
  }) {
    contexts.add(context);
    ramadanRequests.add((year, hijriYear));
    return ramadan(year, hijriYear);
  }

  @override
  Future<ApiResult<QiblaDirection>> getQibla(
    TimetableLocation location,
  ) async {
    qiblaRequests.add(location);
    return qibla;
  }

  @override
  Future<ApiResult<PrayerMethodsCatalogue>> getMethodsCatalogue() async =>
      catalogue;
}
