import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/features/quran_hub/data/datasources/collection_reminder_datasource.dart';
import 'package:mishkat_almasabih/features/quran_hub/domain/entities/collection_reminder.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

const _friday = CollectionReminder(
  collectionId: 'friday',
  weekday: DateTime.friday,
  hour: 10,
  title: 'title',
  body: 'body',
);

const _nightly = CollectionReminder(
  collectionId: 'sleep',
  hour: 22,
  title: 'title',
  body: 'body',
);

void main() {
  late tz.Location cairo;

  setUpAll(() {
    tz_data.initializeTimeZones();
    cairo = tz.getLocation('Africa/Cairo');
  });

  tz.TZDateTime at(int month, int day, int hour, [int minute = 0]) =>
      tz.TZDateTime(cairo, 2026, month, day, hour, minute);

  tz.TZDateTime next(CollectionReminder reminder, tz.TZDateTime now) =>
      CollectionReminderDataSource.nextFireAt(reminder, now);

  group('a weekly reminder', () {
    test('falls on the coming Friday from earlier in the week', () {
      // Wednesday 2 December 2026.
      expect(next(_friday, at(12, 2, 15)), at(12, 4, 10));
    });

    test('falls later the same Friday before its hour', () {
      expect(next(_friday, at(12, 4, 9, 59)), at(12, 4, 10));
    });

    test('waits a week once its hour has passed on Friday', () {
      expect(next(_friday, at(12, 4, 10)), at(12, 11, 10));
    });

    test('wraps past Sunday into the next week', () {
      // Saturday 5 December 2026.
      expect(next(_friday, at(12, 5, 8)), at(12, 11, 10));
    });

    test('crosses into the next month', () {
      // Saturday 26 December 2026 to Friday 1 January 2027.
      expect(
        next(_friday, at(12, 26, 8)),
        tz.TZDateTime(cairo, 2027, 1, 1, 10),
      );
    });
  });

  group('a daily reminder', () {
    test('falls today before its hour', () {
      expect(next(_nightly, at(12, 4, 21)), at(12, 4, 22));
    });

    test('falls tomorrow once its hour has passed', () {
      expect(next(_nightly, at(12, 4, 22, 30)), at(12, 5, 22));
    });
  });

  test('keeps the hour across a daylight saving change', () {
    // Egypt moves its clocks forward on the last Friday of April.
    final fireAt = next(_nightly, at(4, 23, 23));

    expect((fireAt.day, fireAt.hour, fireAt.minute), (24, 22, 0));
  });
}
