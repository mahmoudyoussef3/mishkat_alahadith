import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_time_format.dart';

void main() {
  group('arabicWeekdayInitial', () {
    test('is one letter for each day of the week', () {
      // 2026-11-30 is a Monday.
      final letters = [
        for (var day = 0; day < 7; day++)
          arabicWeekdayInitial(DateTime(2026, 11, 30 + day)),
      ];

      expect(letters, ['ن', 'ث', 'ر', 'خ', 'ج', 'س', 'ح']);
    });
  });

  group('formatArabicClockDuration', () {
    test('shows seconds under a minute', () {
      expect(formatArabicClockDuration(const Duration(seconds: 18)), '٠:١٨');
    });

    test('pads the seconds', () {
      expect(
        formatArabicClockDuration(const Duration(minutes: 4, seconds: 5)),
        '٤:٠٥',
      );
    });

    test('adds hours past the hour', () {
      expect(
        formatArabicClockDuration(
          const Duration(hours: 1, minutes: 2, seconds: 3),
        ),
        '١:٠٢:٠٣',
      );
    });

    test('is zero for a negative length', () {
      expect(formatArabicClockDuration(const Duration(seconds: -5)), '٠:٠٠');
    });
  });
}
