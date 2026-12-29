import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/entities/wird_day.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/entities/wird_goals.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/usecases/wird_progress_use_cases.dart';

import '../wird_fakes.dart';

final _now = DateTime(2026, 12, 1, 9, 15);
DateTime _clock() => _now;
final _today = WirdDay.dateOnly(_now);

void main() {
  late FakeWirdProgressRepo repo;

  setUp(() => repo = FakeWirdProgressRepo());

  group('RecordListeningUseCase', () {
    test('adds the seconds to today, under the current goals', () async {
      repo.goals = const WirdGoals(listeningMinutes: 20, readingPages: 3);

      await RecordListeningUseCase(repo, now: _clock)(45);
      await RecordListeningUseCase(repo, now: _clock)(30);

      final day = repo.days[WirdDay.keyOf(_today)]!;
      expect(day.listenedSeconds, 75);
      expect(day.goals, repo.goals);
    });

    test('ignores no time at all', () async {
      await RecordListeningUseCase(repo, now: _clock)(0);

      expect(repo.days, isEmpty);
    });

    test('fails when the goals cannot be read', () async {
      repo.failWith = const UnexpectedFailure();

      final result = await RecordListeningUseCase(repo, now: _clock)(10);

      expect(result, isA<ApiFailure<void>>());
    });
  });

  group('RecordPageReadUseCase', () {
    test('counts a page once however often it is read', () async {
      final record = RecordPageReadUseCase(repo, now: _clock);

      await record(7);
      await record(3);
      await record(7);

      expect(repo.days[WirdDay.keyOf(_today)]!.pagesRead, [3, 7]);
    });

    test('rejects a page the mushaf does not have', () async {
      final record = RecordPageReadUseCase(repo, now: _clock);

      expect(await record(0), isA<ApiFailure<void>>());
      expect(await record(605), isA<ApiFailure<void>>());
      expect(repo.days, isEmpty);
    });
  });

  group('SaveWirdGoalsUseCase', () {
    test('keeps the goals within their limits', () async {
      await SaveWirdGoalsUseCase(repo, now: _clock)(
        const WirdGoals(listeningMinutes: 100000, readingPages: 0),
      );

      expect(repo.goals.listeningMinutes, WirdGoals.maxListeningMinutes);
      expect(repo.goals.readingPages, WirdGoals.minReadingPages);
    });

    test('holds today to the new goals', () async {
      repo.days[WirdDay.keyOf(_today)] = WirdDay(
        date: _today,
        listenedSeconds: 300,
        goals: const WirdGoals(listeningMinutes: 30),
      );

      await SaveWirdGoalsUseCase(repo, now: _clock)(
        const WirdGoals(listeningMinutes: 5, readingPages: 1),
      );

      final insights = (await GetWirdInsightsUseCase(repo, now: _clock)())
          .when(success: (data) => data, failure: (_) => fail('no insights'));
      expect(insights.today.listeningMet, isTrue);
    });

    test('leaves past days under the goals they were earned with', () async {
      final yesterday = WirdDay.shiftDays(_today, 1);
      repo.days[WirdDay.keyOf(yesterday)] = WirdDay(
        date: yesterday,
        listenedSeconds: 900,
        goals: const WirdGoals(listeningMinutes: 15),
      );

      await SaveWirdGoalsUseCase(repo, now: _clock)(
        const WirdGoals(listeningMinutes: 60, readingPages: 10),
      );

      final insights = (await GetWirdInsightsUseCase(repo, now: _clock)())
          .when(success: (data) => data, failure: (_) => fail('no insights'));
      expect(insights.currentStreak, 1);
    });

    test('does not touch today when the goals cannot be saved', () async {
      repo.failWith = const UnexpectedFailure();

      final result = await SaveWirdGoalsUseCase(repo, now: _clock)(
        WirdGoals.defaults,
      );

      expect(result, isA<ApiFailure<void>>());
      expect(repo.days, isEmpty);
    });
  });

  group('GetWirdInsightsUseCase', () {
    test('fails when the record cannot be read', () async {
      repo.failWith = const UnexpectedFailure();

      expect(
        await GetWirdInsightsUseCase(repo, now: _clock)(),
        isA<ApiFailure<Object?>>(),
      );
    });
  });
}
