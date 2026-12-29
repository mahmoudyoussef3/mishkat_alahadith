import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/features/hadith_daily/data/datasources/daily_hadith_reminder_datasource.dart';
import 'package:mishkat_almasabih/features/hadith_daily/data/models/daily_hadith_notification.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;

/// Keeps scheduled notifications in memory, and refuses past times as the
/// real plugin does.
class _FakePlugin implements FlutterLocalNotificationsPlugin {
  final Map<int, PendingNotificationRequest> pending = {};

  @override
  Future<List<PendingNotificationRequest>>
  pendingNotificationRequests() async => pending.values.toList();

  @override
  Future<void> cancel(int id, {String? tag}) async => pending.remove(id);

  @override
  Future<void> zonedSchedule(
    int id,
    String? title,
    String? body,
    tz.TZDateTime scheduledDate,
    NotificationDetails notificationDetails, {
    required UILocalNotificationDateInterpretation
    uiLocalNotificationDateInterpretation,
    bool androidAllowWhileIdle = false,
    AndroidScheduleMode? androidScheduleMode,
    String? payload,
    DateTimeComponents? matchDateTimeComponents,
  }) async {
    if (!scheduledDate.isAfter(DateTime.now())) {
      throw ArgumentError.value(scheduledDate, 'scheduledDate', 'is past');
    }
    pending[id] = PendingNotificationRequest(id, title, body, payload);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

DailyHadithNotification _notification(int id, DateTime fireAt) =>
    DailyHadithNotification(
      id: id,
      title: 'حديث اليوم',
      body: 'إنما الأعمال بالنيات',
      subtitle: 'متفق عليه',
      payload: 'daily_hadith:20788',
      fireAt: fireAt,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const legacyReminder = PendingNotificationRequest(
    1001,
    'الحديث اليومي',
    'هل قرأت الحديث اليوم؟ خذ لحظة للتأمل.',
    'hadithDaily',
  );

  late _FakePlugin plugin;
  late DateTime now;
  late DailyHadithReminderDataSource dataSource;

  setUp(() {
    plugin = _FakePlugin();
    now = DateTime.now();
    dataSource = DailyHadithReminderDataSource(plugin: plugin, now: () => now);
  });

  test(
    'skips one that fell due while the sync ran, keeping the rest',
    () async {
      await dataSource.schedule([
        _notification(1, now.subtract(const Duration(seconds: 1))),
        _notification(2, now.add(const Duration(days: 1))),
      ]);

      expect(plugin.pending.keys, [2]);
    },
  );

  test('replaces the daily hadith notifications already pending', () async {
    plugin.pending[9] = const PendingNotificationRequest(
      9,
      'حديث اليوم',
      'old',
      'daily_hadith:20000',
    );

    await dataSource.schedule([
      _notification(1, now.add(const Duration(days: 1))),
    ]);

    expect(plugin.pending.keys, [1]);
  });

  test('sync replaces the legacy minute reminder with the daily one', () async {
    plugin.pending[legacyReminder.id] = legacyReminder;

    await dataSource.schedule([
      _notification(1, now.add(const Duration(days: 1))),
    ]);

    expect(plugin.pending.keys, [1]);
  });

  test(
    'turning reminders off also cancels the legacy minute reminder',
    () async {
      plugin.pending[legacyReminder.id] = legacyReminder;

      await dataSource.cancelAll();

      expect(plugin.pending, isEmpty);
    },
  );

  test('cancelling leaves every other kind of notification alone', () async {
    plugin.pending
      ..[1] = const PendingNotificationRequest(1, '', '', 'daily_hadith:20788')
      ..[2] = const PendingNotificationRequest(2, '', '', 'daily_ayah:2:1:1')
      ..[3] = const PendingNotificationRequest(3, '', '', null)
      ..[1001] = const PendingNotificationRequest(1001, '', '', 'quran_wird');

    await dataSource.cancelAll();

    expect(plugin.pending.keys, unorderedEquals([2, 3, 1001]));
  });

  test("keeps the reader's choice from the server-sent notification", () async {
    SharedPreferences.setMockInitialValues({
      'daily_hadith_notification_enabled': false,
    });

    expect(await dataSource.isEnabled(), isFalse);
  });
}
