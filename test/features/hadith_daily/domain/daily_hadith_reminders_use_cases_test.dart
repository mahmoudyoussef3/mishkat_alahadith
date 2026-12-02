import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/hadith_daily/domain/usecases/get_daily_hadith_for_day_use_case.dart';
import 'package:mishkat_almasabih/features/hadith_daily/domain/usecases/schedule_daily_hadith_reminders_use_case.dart';
import 'package:mishkat_almasabih/features/hadith_daily/domain/usecases/set_daily_hadith_notification_enabled_use_case.dart';

import '../daily_hadith_fakes.dart';

void main() {
  const hour = ScheduleDailyHadithRemindersUseCase.reminderHour;
  final today = DateTime(2026, 12, 1);
  final tomorrow = DateTime(2026, 12, 2);

  late FakeDailyHadithRepo repo;
  late FakeDailyHadithNotificationRepo notifications;

  ScheduleDailyHadithRemindersUseCase scheduleAt(DateTime now) =>
      ScheduleDailyHadithRemindersUseCase(repo, notifications, now: () => now);

  setUp(() {
    repo = FakeDailyHadithRepo(
      planned: [dailyHadithOn(today, 'a'), dailyHadithOn(tomorrow, 'b')],
    );
    notifications = FakeDailyHadithNotificationRepo();
  });

  group('ScheduleDailyHadithRemindersUseCase', () {
    test("includes today's reminder before its hour", () async {
      await scheduleAt(DateTime(2026, 12, 1, hour - 1))();

      expect(notifications.scheduled.single.map((r) => r.fireAt), [
        DateTime(2026, 12, 1, hour),
        DateTime(2026, 12, 2, hour),
      ]);
    });

    test("leaves out today's reminder once its hour has come", () async {
      await scheduleAt(DateTime(2026, 12, 1, hour))();

      expect(
        notifications.scheduled.single.map((r) => r.dailyHadith.hadith.id),
        ['b'],
      );
    });

    test('cancels the reminders when the reader turned them off', () async {
      notifications.enabled = false;

      final result = await scheduleAt(today)();

      expect(result, isA<ApiSuccess<void>>());
      expect(notifications.scheduled, isEmpty);
      expect(notifications.cancelCalls, 1);
    });

    test('a call made while another runs waits for it, so the last word '
        'counts', () async {
      final schedule = scheduleAt(DateTime(2026, 12, 1, hour - 1));
      final gate = repo.plannedDaysGate = Completer<void>();

      // A sync reads the choice as on, then waits on the planned days.
      final sync = schedule();
      await pumpEventQueue();
      // The reader turns it off meanwhile.
      notifications.enabled = false;
      final off = schedule();
      await pumpEventQueue();

      expect(notifications.cancelCalls, 0);

      gate.complete();
      await Future.wait([sync, off]);

      // Cancelled after the sync scheduled, so nothing is left to fire.
      expect(notifications.scheduled, hasLength(1));
      expect(notifications.cancelCalls, 1);
    });

    test('touches nothing when the choice cannot be read', () async {
      notifications.failEnabledRead = true;

      final result = await scheduleAt(today)();

      expect(result, isA<ApiFailure<void>>());
      expect(notifications.scheduled, isEmpty);
      expect(notifications.cancelCalls, 0);
    });
  });

  group('SetDailyHadithNotificationEnabledUseCase', () {
    SetDailyHadithNotificationEnabledUseCase setEnabled() =>
        SetDailyHadithNotificationEnabledUseCase(
          notifications,
          scheduleAt(DateTime(2026, 12, 1, hour - 1)),
        );

    test('turning it on schedules the planned days at once', () async {
      notifications.enabled = false;

      final result = await setEnabled()(true);

      expect(result, isA<ApiSuccess<void>>());
      expect(notifications.savedChoices, [true]);
      expect(notifications.scheduled.single, hasLength(2));
    });

    test('turning it off clears the scheduled ones', () async {
      await setEnabled()(false);

      expect(notifications.savedChoices, [false]);
      expect(notifications.cancelCalls, 1);
    });

    test('a refused permission saves nothing and says why', () async {
      notifications.permissionGranted = false;

      final result = await setEnabled()(true);

      expect(
        (result as ApiFailure).failure.message,
        FailureMessages.notificationsDenied,
      );
      expect(notifications.savedChoices, isEmpty);
      expect(notifications.scheduled, isEmpty);
    });
  });

  group('GetDailyHadithForDayUseCase', () {
    test('finds the hadith planned for the day', () async {
      final found = await GetDailyHadithForDayUseCase(repo)(tomorrow);

      expect(found?.id, 'b');
    });

    test("falls back to today's once the day is no longer planned", () async {
      repo.shown = hadith('today');

      final found = await GetDailyHadithForDayUseCase(repo)(
        DateTime(2026, 11, 20),
      );

      expect(found?.id, 'today');
    });
  });
}
