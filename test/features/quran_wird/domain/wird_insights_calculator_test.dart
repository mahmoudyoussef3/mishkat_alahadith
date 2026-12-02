import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/entities/wird_day.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/entities/wird_goals.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/entities/wird_insights.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/services/wird_insights_calculator.dart';

// A Tuesday.
final _now = DateTime(2026, 12, 1, 14, 30);
const _goals = WirdGoals(listeningMinutes: 10, readingPages: 2);

DateTime _ago(int days) => WirdDay.shiftDays(WirdDay.dateOnly(_now), days);

/// A day that met the listening goal only.
WirdDay _listened(int daysAgo, {WirdGoals? goals}) =>
    WirdDay(date: _ago(daysAgo), listenedSeconds: 600, goals: goals);

WirdInsights _calculate(List<WirdDay> days, {WirdGoals goals = _goals}) =>
    WirdInsightsCalculator.calculate(days: days, goals: goals, now: _now);

void main() {
  group('today', () {
    test('is empty when nothing is on record', () {
      final insights = _calculate(const []);

      expect(insights.today.status, WirdDayStatus.none);
      expect(insights.currentStreak, 0);
      expect(insights.bestStreak, 0);
      expect(insights.totalDaysKept, 0);
    });

    test('is started below both goals', () {
      final insights = _calculate([
        WirdDay(date: _ago(0), listenedSeconds: 30),
      ]);

      expect(insights.today.status, WirdDayStatus.started);
      expect(insights.currentStreak, 0);
    });

    test('is kept with one goal met and complete with both', () {
      final kept = _calculate([_listened(0)]);
      final complete = _calculate([
        WirdDay(date: _ago(0), listenedSeconds: 600, pagesRead: const [1, 2]),
      ]);

      expect(kept.today.status, WirdDayStatus.kept);
      expect(complete.today.status, WirdDayStatus.complete);
    });

    test('reports its fractions, capped at one', () {
      final insights = _calculate([
        WirdDay(date: _ago(0), listenedSeconds: 300, pagesRead: const [1, 2, 3]),
      ]);

      expect(insights.today.listeningFraction, 0.5);
      expect(insights.today.readingFraction, 1.0);
    });
  });

  group('streak', () {
    test('counts the days in a row up to today', () {
      final insights = _calculate([_listened(0), _listened(1), _listened(2)]);

      expect(insights.currentStreak, 3);
    });

    test('is not broken by a today that is still to be done', () {
      final insights = _calculate([_listened(1), _listened(2)]);

      expect(insights.currentStreak, 2);
    });

    test('is broken by a missed day', () {
      final insights = _calculate([_listened(0), _listened(2), _listened(3)]);

      expect(insights.currentStreak, 1);
    });

    test('is zero when yesterday was missed and today is not done', () {
      final insights = _calculate([_listened(2), _listened(3)]);

      expect(insights.currentStreak, 0);
    });

    test('is not kept by a day that only started', () {
      final insights = _calculate([
        _listened(0),
        WirdDay(date: _ago(1), listenedSeconds: 60),
        _listened(2),
      ]);

      expect(insights.currentStreak, 1);
    });

    test('is judged by the goals a day was recorded under', () {
      // 10 minutes met a 10-minute goal then; the goal is 30 now.
      final insights = _calculate([
        _listened(1, goals: _goals),
        _listened(0, goals: const WirdGoals(listeningMinutes: 5)),
      ], goals: const WirdGoals(listeningMinutes: 30, readingPages: 10));

      expect(insights.currentStreak, 2);
    });
  });

  group('best streak and totals', () {
    test('keeps the longest run, even an earlier one', () {
      final insights = _calculate([
        _listened(0),
        for (var back = 10; back < 15; back++) _listened(back),
      ]);

      expect(insights.currentStreak, 1);
      expect(insights.bestStreak, 5);
      expect(insights.totalDaysKept, 6);
    });

    test('is at least the current streak', () {
      final insights = _calculate([_listened(0), _listened(1)]);

      expect(insights.bestStreak, 2);
    });

    test('counts days across a daylight saving change as consecutive', () {
      // The clocks change in late March and late October in many zones; the
      // days are still one apart.
      final now = DateTime(2026, 3, 30, 12);
      final days = [
        for (final day in const [27, 28, 29, 30])
          WirdDay(date: DateTime(2026, 3, day), listenedSeconds: 600),
      ];

      final insights = WirdInsightsCalculator.calculate(
        days: days,
        goals: _goals,
        now: now,
      );

      expect(insights.bestStreak, 4);
    });
  });

  group('week', () {
    test('is seven days, oldest first, ending today', () {
      final insights = _calculate([_listened(6), _listened(0)]);

      expect(insights.week, hasLength(7));
      expect(insights.week.first.date, _ago(6));
      expect(insights.week.last.date, _ago(0));
      expect(insights.week.first.isKept, isTrue);
      expect(insights.week[3].status, WirdDayStatus.none);
    });

    test('totals the listening and the pages', () {
      final insights = _calculate([
        WirdDay(date: _ago(0), listenedSeconds: 120, pagesRead: const [5]),
        WirdDay(date: _ago(3), listenedSeconds: 300, pagesRead: const [9, 10]),
        // Outside the week.
        WirdDay(date: _ago(8), listenedSeconds: 900, pagesRead: const [1]),
      ]);

      expect(insights.weekListenedSeconds, 420);
      expect(insights.weekPagesRead, 3);
    });
  });
}
