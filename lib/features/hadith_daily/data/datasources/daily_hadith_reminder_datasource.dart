import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:mishkat_almasabih/core/notification/daily_hadith_payload.dart';
import 'package:mishkat_almasabih/core/notification/local_notification.dart';
import 'package:mishkat_almasabih/core/notification/notification_choice.dart';
import 'package:mishkat_almasabih/core/notification/notification_style.dart';
import 'package:timezone/timezone.dart' as tz;

import '../models/daily_hadith_notification.dart';

/// The daily "حديث اليوم" notification: the reader's choice, and the
/// notifications themselves, scheduled ahead on the device one per day.
class DailyHadithReminderDataSource {
  /// On unless the reader turned it off. The same key the server-sent
  /// notification used, so the reader's earlier choice still holds.
  static const NotificationChoice _choice = NotificationChoice(
    'daily_hadith_notification_enabled',
    defaultEnabled: true,
  );

  static const String _channelId = 'daily_hadith_reminder';
  static const String _channelName = 'حديث اليوم';
  static const String _channelDescription = 'حديث نبوي شريف كل يوم';

  final FlutterLocalNotificationsPlugin _plugin;
  final DateTime Function() _now;

  DailyHadithReminderDataSource({
    FlutterLocalNotificationsPlugin? plugin,
    DateTime Function()? now,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin(),
       _now = now ?? DateTime.now;

  Future<bool> isEnabled() => _choice.isEnabled();

  /// Returns whether the choice was saved; see [NotificationChoice.setEnabled].
  Future<bool> setEnabled(bool enabled) => _choice.setEnabled(enabled);

  /// Replaces the pending daily hadith notifications with [notifications].
  ///
  /// Inexact on purpose: a few minutes either way does not matter for a
  /// daily reminder, and needs no exact alarm permission.
  Future<void> schedule(List<DailyHadithNotification> notifications) async {
    await LocalNotification.configureLocalTimeZone();
    await cancelAll();
    for (final notification in notifications) {
      // One that fell due while the sync ran would be refused, and take the
      // rest of the days down with it.
      if (!notification.fireAt.isAfter(_now())) continue;
      await _plugin.zonedSchedule(
        notification.id,
        notification.title,
        notification.body,
        tz.TZDateTime.from(notification.fireAt, tz.local),
        _details(notification),
        payload: notification.payload,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    }
  }

  /// Cancels every pending daily hadith notification, found by its payload
  /// so no other kind of notification is touched.
  Future<void> cancelAll() async {
    final pending = await _plugin.pendingNotificationRequests();
    for (final request in pending) {
      // The removed Daily Zekr feature scheduled this every minute. The OS
      // can keep repeating it across upgrades until we explicitly cancel it.
      final isLegacyReminder =
          request.id == 1001 && request.payload == 'hadithDaily';
      if (isLegacyReminder ||
          DailyHadithPayload.tryParse(request.payload) != null) {
        await _plugin.cancel(request.id);
      }
    }
  }

  NotificationDetails _details(DailyHadithNotification notification) =>
      NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDescription,
          icon: 'ic_notification',
          color: NotificationStyle.accent,
          subText: notification.subtitle,
          // A hadith is often longer than one line; show all of it.
          styleInformation: BigTextStyleInformation(notification.body),
        ),
        iOS: DarwinNotificationDetails(subtitle: notification.subtitle),
      );
}
