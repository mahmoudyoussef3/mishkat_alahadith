import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/entities/date_conversion.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/entities/hijri_date.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/entities/islamic_event.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/usecases/get_islamic_events_use_case.dart';

import '../islamic_calendar_fakes.dart';

void main() {
  late FakeIslamicCalendarRepo repo;
  late GetIslamicEventsUseCase useCase;

  setUp(() {
    repo = FakeIslamicCalendarRepo();
    useCase = GetIslamicEventsUseCase(repo);
  });

  Future<IslamicEventsOverview> overview() async =>
      ((await useCase()) as ApiSuccess<IslamicEventsOverview>).data;

  group('countdown', () {
    test('counts the days from today to the next event', () async {
      // 18 Jumada II 1448 is 28 Nov 2026; 27 Rajab 1448 is 5 Jan 2027.
      final upcoming = (await overview()).upcoming!;

      expect(upcoming.gregorianDate, DateTime.utc(2027, 1, 5));
      expect(upcoming.daysRemaining, 38);
    });

    test(
      'converts the event in the current Hijri year when still ahead',
      () async {
        await useCase();

        expect(repo.hijriConversions.single, (year: 1448, month: 7, day: 27));
      },
    );

    test('converts it in the next Hijri year once passed', () async {
      repo.events = ApiResult.success(
        eventsCalendar(
          next: const NextIslamicEvent(
            name: 'Islamic New Year',
            month: 1,
            day: 1,
          ),
        ),
      );

      final upcoming = (await overview()).upcoming!;

      expect(repo.hijriConversions.single, (year: 1449, month: 1, day: 1));
      expect(upcoming.hijriYear, 1449);
    });

    test('takes the event with its description from the list', () async {
      final upcoming = (await overview()).upcoming!;

      expect(upcoming.event.description, 'Night Journey');
    });

    test(
      'keeps the event without a countdown when it cannot be converted',
      () async {
        repo.gregorianFromHijriResult = const ApiResult.failure(offline);

        final upcoming = (await overview()).upcoming!;

        expect(upcoming.event.name, "Isra and Mi'raj");
        expect(upcoming.gregorianDate, isNull);
        expect(upcoming.daysRemaining, isNull);
      },
    );

    test('has nothing upcoming when the service names no next event', () async {
      repo.events = ApiResult.success(eventsCalendar(next: null));

      expect((await overview()).upcoming, isNull);
      expect(repo.hijriConversions, isEmpty);
    });

    test('marks the next event in the list', () async {
      final result = await overview();

      expect(result.isUpcoming(isra), isTrue);
      expect(result.isUpcoming(newYear), isFalse);
    });
  });

  test('passes on a failure to read the events', () async {
    repo.events = const ApiResult.failure(offline);

    final result = await useCase();

    expect((result as ApiFailure).failure, isA<NetworkFailure>());
  });

  group('hijriYearOfNext', () {
    const today = HijriDate(year: 1448, month: 6, day: 18);

    test('is this year for a later month', () {
      expect(
        GetIslamicEventsUseCase.hijriYearOfNext(today: today, month: 7, day: 1),
        1448,
      );
    });

    test('is this year for a later day of this month', () {
      expect(
        GetIslamicEventsUseCase.hijriYearOfNext(
          today: today,
          month: 6,
          day: 19,
        ),
        1448,
      );
    });

    test('is this year for today itself', () {
      expect(
        GetIslamicEventsUseCase.hijriYearOfNext(
          today: today,
          month: 6,
          day: 18,
        ),
        1448,
      );
    });

    test('is next year for an earlier day', () {
      expect(
        GetIslamicEventsUseCase.hijriYearOfNext(
          today: today,
          month: 3,
          day: 12,
        ),
        1449,
      );
    });
  });

  group('daysUntil', () {
    test('counts calendar days whatever the hour', () {
      expect(
        GetIslamicEventsUseCase.daysUntil(
          from: DateTime(2026, 11, 28, 23, 59),
          to: DateTime.utc(2026, 11, 29),
        ),
        1,
      );
    });

    test('is zero on the day itself', () {
      expect(
        GetIslamicEventsUseCase.daysUntil(
          from: DateTime.utc(2027, 1, 5),
          to: DateTime.utc(2027, 1, 5),
        ),
        0,
      );
    });

    test('never goes below zero', () {
      expect(
        GetIslamicEventsUseCase.daysUntil(
          from: DateTime.utc(2027, 1, 6),
          to: DateTime.utc(2027, 1, 5),
        ),
        0,
      );
    });

    test('spans a leap day', () {
      expect(
        GetIslamicEventsUseCase.daysUntil(
          from: DateTime.utc(2028, 2, 28),
          to: DateTime.utc(2028, 3, 1),
        ),
        2,
      );
    });
  });

  test('today comes from the events answer', () async {
    final result = await overview();

    expect(
      result.today,
      DateConversion(gregorian: DateTime.utc(2026, 11, 28), hijri: today1448),
    );
  });
}
