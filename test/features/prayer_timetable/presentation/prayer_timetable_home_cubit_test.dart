import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/prayer_slot.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/timetable_context.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/usecases/get_daily_prayer_times_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/usecases/get_prayer_status_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/usecases/get_timetable_context_use_case.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/logic/prayer_timetable_messages.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/presentation/logic/timetable_home/prayer_timetable_home_cubit.dart';

import '../prayer_timetable_fakes.dart';

void main() {
  late FakePrayerTimetableRepo repo;
  late StreamController<void> ticks;
  late DateTime now;
  late PrayerTimetableHomeCubit cubit;

  setUp(() {
    repo = FakePrayerTimetableRepo();
    ticks = StreamController<void>.broadcast();
    now = DateTime(2026, 11, 28, 12, 0);
    cubit = PrayerTimetableHomeCubit(
      GetTimetableContextUseCase(repo),
      GetDailyPrayerTimesUseCase(repo),
      const GetPrayerStatusUseCase(),
      clock: () => now,
      ticker: () => ticks.stream,
    );
  });

  tearDown(() async {
    await cubit.close();
    await ticks.close();
  });

  PrayerTimetableHomeLoaded loaded() => cubit.state as PrayerTimetableHomeLoaded;

  Future<void> tick() async {
    ticks.add(null);
    await pumpEventQueue();
  }

  test('loads today with the current and next prayer', () async {
    await cubit.load();

    final state = loaded();
    expect(state.date, DateTime(2026, 11, 28));
    expect(state.status.current, PrayerSlot.dhuhr);
    expect(state.status.next, PrayerSlot.asr);
    expect(state.nextClock, const PrayerClock(14, 35));
    expect(repo.dayRequests, [DateTime(2026, 11, 28)]);
  });

  test('each tick counts the time to the next prayer down', () async {
    await cubit.load();
    final before = loaded().status.remaining;

    now = now.add(const Duration(seconds: 5));
    await tick();

    expect(loaded().status.remaining, before - const Duration(seconds: 5));
  });

  test('a tick past a prayer time moves the current prayer on', () async {
    await cubit.load();

    now = DateTime(2026, 11, 28, 14, 36);
    await tick();

    expect(loaded().status.current, PrayerSlot.asr);
    expect(loaded().status.next, PrayerSlot.maghrib);
  });

  test('after isha the countdown is to tomorrow\'s fajr', () async {
    now = DateTime(2026, 11, 28, 20, 0);
    repo.day = (date) async => ApiResult.success(
      date.day == 29
          ? dayOn(date, overrides: {PrayerSlot.fajr: (5, 0)})
          : dayOn(date),
    );

    await cubit.load();

    expect(repo.dayRequests, [DateTime(2026, 11, 28), DateTime(2026, 11, 29)]);
    expect(loaded().status.nextAt, DateTime(2026, 11, 29, 5, 0));
    expect(loaded().nextClock, const PrayerClock(5, 0));
  });

  test('isha passing while open fetches tomorrow once', () async {
    now = DateTime(2026, 11, 28, 18, 16);
    await cubit.load();
    repo.day = (_) async => const ApiResult.failure(NetworkFailure());

    now = DateTime(2026, 11, 28, 18, 18);
    await tick();
    await tick();

    expect(repo.dayRequests, [DateTime(2026, 11, 28), DateTime(2026, 11, 29)]);
    expect(loaded().status.nextIsTomorrow, isTrue);
  });

  test('at midnight the new day is loaded', () async {
    now = DateTime(2026, 11, 28, 23, 59, 59);
    await cubit.load();

    now = DateTime(2026, 11, 29, 0, 0, 1);
    await tick();

    expect(loaded().date, DateTime(2026, 11, 29));
    expect(loaded().status.next, PrayerSlot.fajr);
  });

  test('a day that cannot be had shows the failure', () async {
    repo.day = (_) async => const ApiResult.failure(NetworkFailure());

    await cubit.load();

    expect(
      (cubit.state as PrayerTimetableHomeFailure).message,
      FailureMessages.noConnection,
    );
  });

  test('a refusal of the settings says what to change', () async {
    repo.day =
        (_) async =>
            const ApiResult.failure(ServerFailure(FailureMessages.server, 400));

    await cubit.load();

    expect(
      (cubit.state as PrayerTimetableHomeFailure).message,
      PrayerTimetableMessages.invalidSettings,
    );
  });

  test('a silent reload that fails keeps the shown timetable', () async {
    await cubit.load();
    repo.day = (_) async => const ApiResult.failure(NetworkFailure());

    await cubit.load(silent: true);

    expect(cubit.state, isA<PrayerTimetableHomeLoaded>());
  });

  test('changed settings reload on coming back', () async {
    await cubit.load();
    repo.settings = const TimetableSettings(method: 'UmmAlQura', madhab: 'Shafi');

    await cubit.reloadIfContextChanged();

    expect(repo.dayRequests, hasLength(2));
    expect(loaded().context.settings.method, 'UmmAlQura');
  });

  test('unchanged settings do not reload on coming back', () async {
    await cubit.load();

    await cubit.reloadIfContextChanged();

    expect(repo.dayRequests, hasLength(1));
  });

  test('an older load never replaces a newer one', () async {
    final first = Completer<ApiResult<dynamic>>();
    var calls = 0;
    repo.day = (date) async {
      calls++;
      if (calls == 1) {
        await first.future;
        return ApiResult.success(dayOn(DateTime(2026, 1, 1)));
      }
      return ApiResult.success(dayOn(date));
    };

    final older = cubit.load();
    await pumpEventQueue();
    await cubit.load();
    first.complete(const ApiResult.success(null));
    await older;

    expect(loaded().today.date, DateTime(2026, 11, 28));
  });
}
