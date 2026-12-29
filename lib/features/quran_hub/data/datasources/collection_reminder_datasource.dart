import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:mishkat_almasabih/core/notification/local_notification.dart';
import 'package:mishkat_almasabih/core/notification/notification_choice.dart';
import 'package:mishkat_almasabih/core/notification/notification_style.dart';
import 'package:mishkat_almasabih/core/notification/surah_collection_payload.dart';
import 'package:timezone/timezone.dart' as tz;

import '../../domain/entities/collection_reminder.dart';

/// The notifications that suggest a curated collection at its time: the
/// listener's choice, and one repeating notification per reminder.
class CollectionReminderDataSource {
  /// Off until the listener turns it on.
  static const NotificationChoice _choice = NotificationChoice(
    'collection_reminders_enabled',
    defaultEnabled: false,
  );

  /// Clear of the ids other notifications use: daily ayahs from 700 million
  /// up by the day, the wird at 710 million, daily hadiths from 710 million
  /// up by the date, prayers by date in the low hundreds of millions, and
  /// pushes by the second they arrive.
  static const int _idBase = 720000000;

  /// Ids kept for reminders, so ones dropped from the list are still
  /// cleared.
  static const int _idSlots = 16;

  static const String _channelId = 'quran_collections';
  static const String _channelName = 'مجموعات مختارة';
  static const String _channelDescription =
      'اقتراح سورة الكهف يوم الجمعة وسور الصباح وقبل النوم في أوقاتها';

  final FlutterLocalNotificationsPlugin _plugin;

  CollectionReminderDataSource({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  Future<bool> isEnabled() => _choice.isEnabled();

  Future<bool> setEnabled(bool enabled) => _choice.setEnabled(enabled);

  /// Replaces the pending reminders with [reminders], each repeating every
  /// week on its day, or every day, at its time.
  ///
  /// Inexact on purpose: a few minutes either way does not matter for a
  /// suggestion, and needs no exact alarm permission.
  Future<void> schedule(List<CollectionReminder> reminders) async {
    if (reminders.length > _idSlots) {
      throw ArgumentError.value(
        reminders.length,
        'reminders',
        'at most $_idSlots',
      );
    }
    await LocalNotification.configureLocalTimeZone();
    await cancel();
    final now = tz.TZDateTime.now(tz.local);
    for (final (index, reminder) in reminders.indexed) {
      await _plugin.zonedSchedule(
        _idBase + index,
        reminder.title,
        reminder.body,
        nextFireAt(reminder, now),
        _details,
        payload: SurahCollectionPayload(reminder.collectionId).encode(),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents:
            reminder.weekday == null
                ? DateTimeComponents.time
                : DateTimeComponents.dayOfWeekAndTime,
      );
    }
  }

  Future<void> cancel() async {
    for (var slot = 0; slot < _idSlots; slot++) {
      await _plugin.cancel(_idBase + slot);
    }
  }

  /// The first time after [now] that [reminder] falls due, in [now]'s zone.
  ///
  /// Built from the date, not by adding hours, so a daylight saving change
  /// cannot move it off the hour.
  static tz.TZDateTime nextFireAt(
    CollectionReminder reminder,
    tz.TZDateTime now,
  ) {
    tz.TZDateTime on(int daysAhead) => tz.TZDateTime(
      now.location,
      now.year,
      now.month,
      now.day + daysAhead,
      reminder.hour,
      reminder.minute,
    );

    final weekday = reminder.weekday;
    if (weekday == null) {
      final today = on(0);
      return today.isAfter(now) ? today : on(1);
    }
    // Dart's % is never negative: a day already past this week wraps on.
    final ahead = (weekday - now.weekday) % 7;
    final thisWeek = on(ahead);
    return thisWeek.isAfter(now) ? thisWeek : on(ahead + 7);
  }

  static const NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      icon: 'ic_notification',
      color: NotificationStyle.accent,
    ),
    iOS: DarwinNotificationDetails(),
  );
}
