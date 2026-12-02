import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/helpers/epoch_day.dart';

void main() {
  test('counts days from 1 January 1970', () {
    expect(epochDayOf(DateTime(1970, 1, 1)), 0);
    expect(epochDayOf(DateTime(1970, 1, 2)), 1);
  });

  test('gives every moment of a day the same number', () {
    expect(
      epochDayOf(DateTime(2026, 12, 1, 23, 59)),
      epochDayOf(DateTime(2026, 12, 1)),
    );
  });

  test('dayOfEpochDay gives back local midnight of the day', () {
    final day = dayOfEpochDay(epochDayOf(DateTime(2026, 12, 1, 15)));

    expect(day, DateTime(2026, 12, 1));
  });
}
