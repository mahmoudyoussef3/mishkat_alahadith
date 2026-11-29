import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_client.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/device_timezone_datasource.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/data/datasources/islamic_calendar_remote_datasource.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/entities/date_conversion.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/entities/hijri_date.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/entities/hijri_months.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/entities/islamic_event.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/entities/moon.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/repos/islamic_calendar_repo.dart';

// ── Trimmed copies of the real answers (samples/*.json) ─────────────────

Map<String, dynamic> todayJson() => {
  'gregorian': {
    'date': '2026-11-28',
    'formatted': 'Saturday, November 28, 2026',
    'day_of_week': 'Saturday',
    'day': 28,
    'month': 11,
    'month_name': 'November',
    'year': 2026,
  },
  'hijri': {
    'date': '1448-06-18',
    'formatted': '18 Jumada al-thani 1448 AH',
    'day': 18,
    'month': 6,
    'month_name': 'Jumada al-thani',
    'month_name_arabic': 'جُمَادَىٰ الثَّانِيَة',
    'year': 1448,
    'days_in_month': 29,
    'era': 'AH (After Hijra)',
  },
  'islamic_info': {'calculation': 'Umm al-Qura calendar'},
  'timezone': 'Africa/Cairo',
};

Map<String, dynamic> gregorianDateJson() => {
  'hijri': {
    'date': '1448-09-01',
    'formatted': '1 Ramadan 1448 AH',
    'day': 1,
    'month': 9,
    'month_name': 'Ramadan',
    'month_name_arabic': 'رَمَضَان',
    'year': 1448,
    'days_in_month': 29,
  },
  'gregorian': {
    'date': '2027-02-08',
    'formatted': 'Monday, February 08, 2027',
    'day_of_week': 'Monday',
    'day': 8,
    'month': 2,
    'month_name': 'February',
    'year': 2027,
  },
};

Map<String, dynamic> islamicMonthsJson() => {
  'months': [
    {
      'number': 1,
      'name_english': 'Muharram',
      'name_arabic': 'مُحَرَّم',
      'significance':
          'First month of Islamic calendar, one of the four sacred months.',
    },
    {
      'number': 2,
      'name_english': 'Safar',
      'name_arabic': 'صَفَر',
      'significance': 'Second month.',
    },
  ],
  'total_months': 12,
};

Map<String, dynamic> eventsJson() => {
  'current_hijri_date': todayJson(),
  'next_event': {
    'name': "Isra and Mi'raj",
    'hijri_date': '27 Rajab 1448 AH',
    'month': 7,
    'day': 27,
  },
  'events': [
    {
      'month': 1,
      'day': 1,
      'name': 'Islamic New Year',
      'description': 'Beginning of new Hijri year',
    },
    {
      'month': 7,
      'day': 27,
      'name': "Isra and Mi'raj",
      'description': 'Night Journey of Prophet Muhammad (PBUH)',
    },
    {
      'month': 12,
      'day': 10,
      'name': 'Eid al-Adha',
      'description': 'Festival of Sacrifice',
    },
  ],
  'note': 'Exact dates may vary by 1-2 days depending on local moon sighting.',
};

Map<String, dynamic> moonJson() => {
  'gregorian': {'year': 2026, 'month': 11, 'day': 28, 'date': '2026-11-28'},
  'hijri': {
    'year': 1448,
    'month': 6,
    'day': 18,
    'month_name': 'Jumada al-Thani',
    'month_arabic': 'جُمَادَى الثَّانِيَة',
    'days_in_month': 29,
    'date_formatted': '18 Jumada al-Thani 1448 AH',
    'month_note': null,
    'is_sacred_month': false,
  },
  'moon': {
    'calculated_at': '2026-11-27T23:06:22.438Z',
    'age_days': 18.67,
    'phase': 'Waning Gibbous',
    'illumination_pct': '84.7',
    'crescent_visibility': 'waning',
    'crescent_note': 'Moon is waning and rises after midnight.',
    'last_new_moon': '2026-11-09',
    'next_new_moon': '2026-12-09',
    'last_new_moon_utc': '2026-11-09T07:01:56.650Z',
    'next_new_moon_utc': '2026-12-09T00:51:45.770Z',
  },
  'disclaimer': 'Astronomical calculation only.',
  'timezone': 'Africa/Cairo',
};

Map<String, dynamic> moonPhasesJson() => {
  'count': 2,
  'new_moons': [
    {
      'lunation': 333,
      'new_moon': {
        'date': '2026-12-09',
        'time_utc': '00:51',
        'gregorian': {'year': 2026, 'month': 12, 'day': 9},
        'hijri': {
          'year': 1448,
          'month': 6,
          'day': 29,
          'month_name': 'Jumada al-Thani',
        },
      },
      'expected_crescent': {
        'date': '2026-12-10',
        'hijri_month_starting': 'Rajab',
      },
    },
    {
      'lunation': 339,
      'new_moon': {
        'date': '2027-06-04',
        'time_utc': '19:40',
        'gregorian': {'year': 2027, 'month': 6, 'day': 4},
        'hijri': {
          'year': 1448,
          'month': 12,
          'day': 29,
          'month_name': 'Dhul Hijjah',
        },
      },
      'expected_crescent': {
        'date': '2027-06-05',
        'hijri_month_starting': 'Muharram',
      },
    },
  ],
};

Map<String, dynamic> moonMonthsJson() => {
  'hijri_year': 1448,
  'total_days': 355,
  'months': [
    {
      'number': 1,
      'name': 'Muharram',
      'arabic': 'مُحَرَّم',
      'days': 29,
      'sacred': true,
      'note': 'First month of the Islamic year.',
    },
    {
      'number': 2,
      'name': 'Safar',
      'arabic': 'صَفَر',
      'days': 30,
      'sacred': false,
      'note': null,
    },
  ],
};

Map<String, dynamic> moonHijriJson() => {
  'gregorian': {'year': 2026, 'month': 11, 'day': 28, 'date': '2026-11-28'},
  'hijri': {
    'year': 1448,
    'month': 6,
    'day': 18,
    'month_name': 'Jumada al-Thani',
    'month_arabic': 'جُمَادَى الثَّانِيَة',
    'days_in_month': 29,
    'date_formatted': '18 Jumada al-Thani 1448 AH',
    'is_sacred_month': false,
    'month_note': null,
  },
  'note': 'Based on the Umm al-Qura calendar.',
};

Map<String, dynamic> moonGregorianJson() => {
  'hijri': {
    'year': 1448,
    'month': 7,
    'day': 1,
    'month_name': 'Rajab',
    'month_arabic': 'رَجَب',
    'days_in_month': 30,
    'date_formatted': '1 Rajab 1448 AH',
    'is_sacred_month': true,
    'month_note': 'One of the four sacred months.',
  },
  'gregorian': {'year': 2026, 'month': 12, 'day': 10, 'date': '2026-12-10'},
  'note': 'Based on the Umm al-Qura calendar.',
};

// ── Data-layer fakes ─────────────────────────────────────────────────────

/// An [UmmahApiClient] that records each GET and answers from [answers]
/// by path.
class FakeUmmahApiClient implements UmmahApiClient {
  final Map<String, Map<String, dynamic>> answers;
  final List<({String path, Map<String, Object?>? query})> requests = [];

  FakeUmmahApiClient([this.answers = const {}]);

  @override
  Future<Map<String, dynamic>> getData(
    String path, {
    Map<String, Object?>? query,
  }) async {
    requests.add((path: path, query: query));
    return answers[path] ?? const {};
  }

  @override
  Future<Map<String, dynamic>> getBody(
    String path, {
    Map<String, Object?>? query,
  }) => getData(path, query: query);

  @override
  Future<Map<String, dynamic>> postData(
    String path, {
    required Map<String, Object?> body,
  }) => throw UnimplementedError();

  @override
  bool get hasApiKey => false;
}

/// A device time zone that is [zone]; null as if the platform could not
/// tell.
class FakeDeviceTimezone extends DeviceTimezoneDataSource {
  String? zone;

  FakeDeviceTimezone([this.zone = 'Africa/Cairo']);

  @override
  Future<String?> currentTimezone() async => zone;
}

/// A remote data source answering from the sample maps, or with [error]
/// when one is set; records what was asked.
class FakeIslamicCalendarRemote implements IslamicCalendarRemoteDataSource {
  Object? error;
  final List<String> calls = [];
  final List<String?> timezones = [];

  Future<Map<String, dynamic>> _answer(
    String call,
    Map<String, dynamic> Function() json, {
    String? timezone,
  }) async {
    calls.add(call);
    timezones.add(timezone);
    final error = this.error;
    if (error != null) throw error;
    return json();
  }

  @override
  Future<Map<String, dynamic>> hijriDate({DateTime? date, String? timezone}) =>
      _answer('hijriDate', todayJson, timezone: timezone);

  @override
  Future<Map<String, dynamic>> gregorianDate({
    required int year,
    required int month,
    required int day,
  }) => _answer('gregorianDate', gregorianDateJson);

  @override
  Future<Map<String, dynamic>> todayHijri({String? timezone}) =>
      _answer('todayHijri', todayJson, timezone: timezone);

  @override
  Future<Map<String, dynamic>> islamicMonths() =>
      _answer('islamicMonths', islamicMonthsJson);

  @override
  Future<Map<String, dynamic>> islamicEvents({String? timezone}) =>
      _answer('islamicEvents', eventsJson, timezone: timezone);

  @override
  Future<Map<String, dynamic>> moon({DateTime? date, String? timezone}) =>
      _answer('moon', moonJson, timezone: timezone);

  @override
  Future<Map<String, dynamic>> moonPhases({required int count}) =>
      _answer('moonPhases', moonPhasesJson);

  @override
  Future<Map<String, dynamic>> moonMonths({int? year}) =>
      _answer('moonMonths', moonMonthsJson);

  @override
  Future<Map<String, dynamic>> moonHijri(DateTime date) =>
      _answer('moonHijri', moonHijriJson);

  @override
  Future<Map<String, dynamic>> moonGregorian({
    required int year,
    required int month,
    required int day,
  }) => _answer('moonGregorian', moonGregorianJson);
}

// ── Domain fakes ─────────────────────────────────────────────────────────

const HijriDate today1448 = HijriDate(
  year: 1448,
  month: 6,
  day: 18,
  monthName: 'Jumada al-thani',
  monthNameArabic: 'جمادى الآخرة',
  daysInMonth: 29,
);

final DateConversion todayConversion = DateConversion(
  gregorian: DateTime.utc(2026, 11, 28),
  hijri: today1448,
);

const IslamicEvent isra = IslamicEvent(
  month: 7,
  day: 27,
  name: "Isra and Mi'raj",
  description: 'Night Journey',
);

const IslamicEvent newYear = IslamicEvent(
  month: 1,
  day: 1,
  name: 'Islamic New Year',
);

IslamicEventsCalendar eventsCalendar({
  NextIslamicEvent? next = const NextIslamicEvent(
    name: "Isra and Mi'raj",
    month: 7,
    day: 27,
  ),
  HijriDate today = today1448,
}) => IslamicEventsCalendar(
  today: DateConversion(gregorian: DateTime.utc(2026, 11, 28), hijri: today),
  next: next,
  events: const [newYear, isra],
);

MoonSnapshot moonSnapshot({
  MoonPhase phase = MoonPhase.waningGibbous,
  double illuminationPct = 84.7,
  double ageDays = 18.67,
}) => MoonSnapshot(
  gregorian: DateTime.utc(2026, 11, 28),
  hijri: today1448,
  ageDays: ageDays,
  phase: phase,
  phaseName: 'Waning Gibbous',
  illuminationPct: illuminationPct,
);

NewMoon newMoon({int lunation = 333}) => NewMoon(
  lunation: lunation,
  conjunctionUtc: DateTime.utc(2026, 12, 9, 0, 51),
  hijri: const HijriDate(year: 1448, month: 6, day: 29),
  startingMonth: 7,
  expectedCrescent: DateTime.utc(2026, 12, 10),
);

const HijriYearCalendar year1448 = HijriYearCalendar(
  hijriYear: 1448,
  totalDays: 355,
  months: [
    HijriYearMonth(
      number: 1,
      name: 'Muharram',
      nameArabic: 'مُحَرَّم',
      days: 29,
      isSacred: true,
      note: 'First month of the Islamic year.',
    ),
    HijriYearMonth(number: 2, name: 'Safar', nameArabic: '', days: 30),
  ],
);

const List<IslamicMonth> islamicMonths = [
  IslamicMonth(
    number: 1,
    nameEnglish: 'Muharram',
    nameArabic: 'مُحَرَّم',
    significance: 'First month, one of the four sacred months.',
  ),
  IslamicMonth(
    number: 2,
    nameEnglish: 'Safar',
    nameArabic: 'صَفَر',
    significance: 'Second month.',
  ),
];

/// A repository answering with the results set on it; records what was
/// asked.
class FakeIslamicCalendarRepo implements IslamicCalendarRepo {
  ApiResult<DateConversion> today = ApiResult.success(todayConversion);
  ApiResult<DateConversion> hijriFromGregorianResult = ApiResult.success(
    todayConversion,
  );
  ApiResult<DateConversion> gregorianFromHijriResult = ApiResult.success(
    DateConversion(
      gregorian: DateTime.utc(2027, 1, 5),
      hijri: const HijriDate(year: 1448, month: 7, day: 27),
    ),
  );
  ApiResult<List<IslamicMonth>> months = const ApiResult.success(islamicMonths);
  ApiResult<IslamicEventsCalendar> events = ApiResult.success(eventsCalendar());
  ApiResult<MoonSnapshot> moon = ApiResult.success(moonSnapshot());
  ApiResult<List<NewMoon>> newMoons = ApiResult.success([newMoon()]);
  ApiResult<HijriYearCalendar> yearCalendar = const ApiResult.success(year1448);
  ApiResult<AstronomicalConversion> astronomical = ApiResult.success(
    AstronomicalConversion(
      gregorian: DateTime.utc(2026, 11, 28),
      hijri: today1448,
    ),
  );

  final List<({int year, int month, int day})> hijriConversions = [];
  final List<DateTime> gregorianConversions = [];
  final List<DateTime?> moonDates = [];
  final List<int?> yearsAsked = [];
  final List<int> newMoonCounts = [];

  @override
  Future<ApiResult<DateConversion>> getTodayHijri() async => today;

  @override
  Future<ApiResult<DateConversion>> hijriFromGregorian(DateTime date) async {
    gregorianConversions.add(date);
    return hijriFromGregorianResult;
  }

  @override
  Future<ApiResult<DateConversion>> gregorianFromHijri({
    required int year,
    required int month,
    required int day,
  }) async {
    hijriConversions.add((year: year, month: month, day: day));
    return gregorianFromHijriResult;
  }

  @override
  Future<ApiResult<List<IslamicMonth>>> getIslamicMonths() async => months;

  @override
  Future<ApiResult<IslamicEventsCalendar>> getIslamicEvents() async => events;

  @override
  Future<ApiResult<MoonSnapshot>> getMoon({DateTime? date}) async {
    moonDates.add(date);
    return moon;
  }

  @override
  Future<ApiResult<List<NewMoon>>> getNewMoons({int count = 12}) async {
    newMoonCounts.add(count);
    return newMoons;
  }

  @override
  Future<ApiResult<HijriYearCalendar>> getHijriYearCalendar({int? year}) async {
    yearsAsked.add(year);
    return yearCalendar;
  }

  @override
  Future<ApiResult<AstronomicalConversion>> astronomicalHijri(
    DateTime date,
  ) async => astronomical;

  @override
  Future<ApiResult<AstronomicalConversion>> astronomicalGregorian({
    required int year,
    required int month,
    required int day,
  }) async => astronomical;
}

const Failure offline = NetworkFailure();
const Failure invalidDay = ServerFailure(FailureMessages.server, 400);
