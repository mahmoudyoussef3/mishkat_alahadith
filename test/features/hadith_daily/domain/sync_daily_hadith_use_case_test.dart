import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/domain/entities/explained_hadith.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/hadith_daily/domain/usecases/schedule_daily_hadith_reminders_use_case.dart';
import 'package:mishkat_almasabih/features/hadith_daily/domain/usecases/sync_daily_hadith_use_case.dart';

import '../daily_hadith_fakes.dart';

void main() {
  final now = DateTime(2026, 12, 1, 7);
  final today = DateTime(2026, 12, 1);
  DateTime dayAfter(int days) => DateTime(2026, 12, 1 + days);

  late FakeDailyHadithRepo repo;
  late FakeDailyHadithNotificationRepo notifications;

  SyncDailyHadithUseCase syncWith({DateTime? at}) => SyncDailyHadithUseCase(
    repo,
    ScheduleDailyHadithRemindersUseCase(
      repo,
      notifications,
      now: () => at ?? now,
    ),
    now: () => at ?? now,
  );

  setUp(() {
    repo = FakeDailyHadithRepo();
    notifications = FakeDailyHadithNotificationRepo();
  });

  test('gives today and the next three days one hadith each', () async {
    final result = await syncWith()();

    expect(result, isA<ApiSuccess<void>>());
    expect(repo.planned.map((d) => d.day), [
      today,
      dayAfter(1),
      dayAfter(2),
      dayAfter(3),
    ]);
    expect(repo.planned.map((d) => d.hadith.id), ['a', 'b', 'c', 'd']);
  });

  test("shows today's hadith on Home and the widget", () async {
    await syncWith()();

    expect(repo.shown?.id, 'a');
  });

  test('keeps the hadith a day was already given', () async {
    repo.planned = [dailyHadithOn(today, 'kept')];

    await syncWith()();

    expect(repo.shown?.id, 'kept');
    expect(repo.planned.first.hadith.id, 'kept');
    expect(repo.planned.map((d) => d.day), [
      today,
      dayAfter(1),
      dayAfter(2),
      dayAfter(3),
    ]);
  });

  test('fetches nothing when every day ahead already has a hadith', () async {
    repo.planned = [
      for (var i = 0; i < SyncDailyHadithUseCase.daysAhead; i++)
        dailyHadithOn(dayAfter(i), 'p$i'),
    ];

    await syncWith()();

    expect(repo.fetchCalls, 0);
    expect(repo.shown?.id, 'p0');
  });

  test('drops the days now past', () async {
    repo.planned = [dailyHadithOn(dayAfter(-1), 'yesterday')];

    await syncWith()();

    expect(repo.planned.map((d) => d.hadith.id), isNot(contains('yesterday')));
  });

  test('offline, keeps the hadith shown last and reports why', () async {
    final previous = hadith('previous');
    repo
      ..shown = previous
      ..failFetch = true;

    final result = await syncWith()();

    expect((result as ApiFailure).failure, isA<NetworkFailure>());
    expect(repo.shown, same(previous));
    expect(repo.savedPlans, isEmpty);
  });

  test('offline, still shows today when it was planned before', () async {
    repo
      ..planned = [dailyHadithOn(today, 'planned')]
      ..failFetch = true;

    await syncWith()();

    expect(repo.shown?.id, 'planned');
  });

  test('plans from scratch when the saved plan cannot be read', () async {
    repo.failPlannedRead = true;

    await syncWith()();

    expect(repo.savedPlans.single, hasLength(SyncDailyHadithUseCase.daysAhead));
  });

  test('schedules a reminder for each planned day still ahead', () async {
    await syncWith()();

    expect(notifications.scheduled.last.map((r) => r.fireAt), [
      for (var i = 0; i < SyncDailyHadithUseCase.daysAhead; i++)
        DateTime(
          2026,
          12,
          1 + i,
          ScheduleDailyHadithRemindersUseCase.reminderHour,
        ),
    ]);
  });

  test('reports a failed reminder schedule, after showing today', () async {
    notifications.failSchedule = true;

    final result = await syncWith()();

    expect(result, isA<ApiFailure<void>>());
    expect(repo.shown?.id, 'a');
  });

  test('two syncs asked for at once share one fetch', () async {
    final sync = syncWith();

    await Future.wait([sync(), sync()]);

    expect(repo.fetchCalls, 1);
  });

  group('planDays', () {
    test('skips a hadith without text', () {
      final plan = SyncDailyHadithUseCase.planDays(
        [],
        [today, dayAfter(1)],
        [
          const ExplainedHadith(id: 'a', hadeeth: '  '),
          hadith('b'),
          hadith('c'),
        ],
      );

      expect(plan.map((d) => d.hadith.id), ['b', 'c']);
    });

    test('skips a hadith already planned for another day', () {
      final plan = SyncDailyHadithUseCase.planDays(
        [dailyHadithOn(today, 'a')],
        [dayAfter(1)],
        [hadith('a'), hadith('b')],
      );

      expect(plan.map((d) => d.hadith.id), ['a', 'b']);
    });

    test('leaves open the days the selection is too short for', () {
      final plan = SyncDailyHadithUseCase.planDays(
        [],
        [today, dayAfter(1), dayAfter(2)],
        [hadith('a')],
      );

      expect(plan.map((d) => d.day), [today]);
    });
  });
}
