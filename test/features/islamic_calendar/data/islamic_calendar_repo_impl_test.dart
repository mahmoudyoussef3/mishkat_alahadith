import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/core/networking/ummah_api/ummah_api_fetcher.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/data/repos/islamic_calendar_repo_impl.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/entities/moon.dart';

import '../../../core/networking/ummah_api/ummah_api_test_doubles.dart';
import '../islamic_calendar_fakes.dart';

void main() {
  late FakeIslamicCalendarRemote remote;
  late FakeDeviceTimezone timezone;
  late InMemoryUmmahApiCache cache;
  late DateTime now;
  late IslamicCalendarRepoImpl repo;

  setUp(() {
    remote = FakeIslamicCalendarRemote();
    timezone = FakeDeviceTimezone();
    now = DateTime(2026, 11, 28, 9);
    cache = InMemoryUmmahApiCache(now: () => now);
    repo = IslamicCalendarRepoImpl(
      remote,
      timezone,
      // The fetcher and the repo share the test's clock.
      UmmahApiFetcher(cache, now: () => now),
      now: () => now,
    );
  });

  T dataOf<T>(ApiResult<T> result) => (result as ApiSuccess<T>).data;

  group('today', () {
    test('reads today in the device zone', () async {
      final today = dataOf(await repo.getTodayHijri());

      expect(today.hijri.day, 18);
      expect(remote.timezones.single, 'Africa/Cairo');
    });

    test('asks without a zone when the device cannot tell', () async {
      timezone.zone = null;

      await repo.getTodayHijri();

      expect(remote.timezones.single, isNull);
    });

    test('asks again each time, today changing', () async {
      await repo.getTodayHijri();
      await repo.getTodayHijri();

      expect(remote.calls, ['todayHijri', 'todayHijri']);
    });

    test('offline, serves the answer kept earlier the same day', () async {
      await repo.getTodayHijri();
      remote.error = offlineError();

      final today = dataOf(await repo.getTodayHijri());

      expect(today.hijri.day, 18);
    });

    test('offline, never serves another day as today', () async {
      await repo.getTodayHijri();
      now = now.add(const Duration(days: 1));
      remote.error = offlineError();

      final result = await repo.getTodayHijri();

      expect((result as ApiFailure).failure, isA<NetworkFailure>());
    });
  });

  group('conversions', () {
    test('keeps a conversion instead of asking again', () async {
      await repo.gregorianFromHijri(year: 1448, month: 9, day: 1);
      await repo.gregorianFromHijri(year: 1448, month: 9, day: 1);

      expect(remote.calls, ['gregorianDate']);
    });

    test('keeps each day under its own key', () async {
      await repo.hijriFromGregorian(DateTime(2026, 11, 28));
      await repo.hijriFromGregorian(DateTime(2026, 11, 29));

      expect(remote.calls, ['hijriDate', 'hijriDate']);
    });

    test('passes a 400 on as a server failure with its code', () async {
      remote.error = statusError(400);

      final result = await repo.gregorianFromHijri(
        year: 1448,
        month: 6,
        day: 30,
      );

      expect(
        (result as ApiFailure).failure,
        isA<ServerFailure>().having((f) => f.statusCode, 'statusCode', 400),
      );
    });

    test('never keeps a refusal', () async {
      remote.error = statusError(400);

      await repo.gregorianFromHijri(year: 1448, month: 6, day: 30);

      expect(cache.entries, isEmpty);
    });

    test('reads the astronomical cross-check', () async {
      final check = dataOf(
        await repo.astronomicalGregorian(year: 1448, month: 7, day: 1),
      );

      expect(check.isSacredMonth, isTrue);
      expect(remote.calls, ['moonGregorian']);
    });

    test('reads the astronomical Hijri day', () async {
      final check = dataOf(
        await repo.astronomicalHijri(DateTime(2026, 11, 28)),
      );

      expect(check.hijri.day, 18);
      expect(remote.calls, ['moonHijri']);
    });
  });

  group('events', () {
    test('reads the events in the device zone', () async {
      final events = dataOf(await repo.getIslamicEvents());

      expect(events.next?.day, 27);
      expect(remote.timezones.single, 'Africa/Cairo');
    });

    test('asks again each time, the next event changing', () async {
      await repo.getIslamicEvents();
      await repo.getIslamicEvents();

      expect(remote.calls, ['islamicEvents', 'islamicEvents']);
    });

    test('offline with nothing kept, fails', () async {
      remote.error = offlineError();

      final result = await repo.getIslamicEvents();

      expect((result as ApiFailure).failure, isA<NetworkFailure>());
    });
  });

  group('months', () {
    test('keeps the month names for a month', () async {
      await repo.getIslamicMonths();
      now = now.add(const Duration(days: 29));
      await repo.getIslamicMonths();

      expect(remote.calls, ['islamicMonths']);
    });

    test('keeps a given year', () async {
      await repo.getHijriYearCalendar(year: 1448);
      await repo.getHijriYearCalendar(year: 1448);

      expect(remote.calls, ['moonMonths']);
    });

    test('asks again for the current year', () async {
      await repo.getHijriYearCalendar();
      await repo.getHijriYearCalendar();

      expect(remote.calls, ['moonMonths', 'moonMonths']);
    });
  });

  group('moon', () {
    test('reads the moon right now in the device zone', () async {
      final moon = dataOf(await repo.getMoon());

      expect(moon.phase, MoonPhase.waningGibbous);
      expect(remote.timezones.single, 'Africa/Cairo');
    });

    test('reads the moon on a day without a zone', () async {
      await repo.getMoon(date: DateTime(2027, 1, 1));

      expect(remote.timezones.single, isNull);
    });

    test('keeps the new moons for a day', () async {
      await repo.getNewMoons();
      now = now.add(const Duration(hours: 23));
      await repo.getNewMoons();
      now = now.add(const Duration(hours: 2));
      await repo.getNewMoons();

      expect(remote.calls, ['moonPhases', 'moonPhases']);
    });

    test('an unreadable answer fails rather than showing nonsense', () async {
      remote.error = const FormatException('broken');

      final result = await repo.getNewMoons();

      expect(result, isA<ApiFailure>());
    });
  });
}
