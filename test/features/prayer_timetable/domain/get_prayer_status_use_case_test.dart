import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/prayer_slot.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/usecases/get_prayer_status_use_case.dart';

import '../prayer_timetable_fakes.dart';

void main() {
  const status = GetPrayerStatusUseCase();
  final date = DateTime(2026, 11, 28);
  final today = dayOn(date);

  DateTime at(int hour, int minute, [int second = 0]) =>
      DateTime(2026, 11, 28, hour, minute, second);

  test('before fajr no time has come and fajr is next', () {
    final result = status(today, at(3, 0));

    expect(result.current, isNull);
    expect(result.next, PrayerSlot.fajr);
    expect(result.remaining, const Duration(hours: 1, minutes: 59));
  });

  test('imsak is never the current or next time', () {
    final result = status(today, at(4, 50));

    expect(result.current, isNull);
    expect(result.next, PrayerSlot.fajr);
  });

  test('between dhuhr and asr, dhuhr is current and asr next', () {
    final result = status(today, at(12, 0));

    expect(result.current, PrayerSlot.dhuhr);
    expect(result.next, PrayerSlot.asr);
    expect(result.nextAt, at(14, 35));
    expect(result.nextIsTomorrow, isFalse);
  });

  test('after sunrise, sunrise is current until dhuhr', () {
    final result = status(today, at(9, 0));

    expect(result.current, PrayerSlot.sunrise);
    expect(result.next, PrayerSlot.dhuhr);
  });

  test('at the very minute of a prayer it is current', () {
    final result = status(today, at(14, 35));

    expect(result.current, PrayerSlot.asr);
    expect(result.next, PrayerSlot.maghrib);
  });

  test('the countdown rounds part of a second up', () {
    final now = at(14, 34, 58).add(const Duration(milliseconds: 300));

    expect(status(today, now).remaining, const Duration(seconds: 2));
  });

  test('after isha the next is fajr from tomorrow\'s timetable', () {
    final tomorrow = dayOn(
      DateTime(2026, 11, 29),
      overrides: {PrayerSlot.fajr: (5, 0)},
    );

    final result = status(today, at(20, 0), tomorrow: tomorrow);

    expect(result.current, PrayerSlot.isha);
    expect(result.next, PrayerSlot.fajr);
    expect(result.nextIsTomorrow, isTrue);
    expect(result.nextAt, DateTime(2026, 11, 29, 5, 0));
    expect(result.remaining, const Duration(hours: 9));
  });

  test('after isha without tomorrow\'s timetable fajr is estimated', () {
    final result = status(today, at(20, 0));

    expect(result.nextIsTomorrow, isTrue);
    expect(result.nextAt, DateTime(2026, 11, 29, 4, 59));
  });
}
