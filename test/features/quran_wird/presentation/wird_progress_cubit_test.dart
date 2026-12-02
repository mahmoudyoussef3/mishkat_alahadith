import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/features/quran/domain/entities/quran_last_read.dart';
import 'package:mishkat_almasabih/features/quran/domain/usecases/get_last_read_use_case.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/entities/wird_day.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/entities/wird_goals.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/usecases/wird_progress_use_cases.dart';
import 'package:mishkat_almasabih/features/quran_wird/presentation/logic/wird_progress_cubit.dart';

import '../../quran/quran_fakes.dart';
import '../wird_fakes.dart';

void main() {
  late DateTime clock;
  late FakeWirdProgressRepo repo;
  late FakeListeningActivityRepo activity;
  late FakeQuranReadingRepo reading;
  late WirdProgressCubit cubit;

  WirdDay today() => repo.days[WirdDay.keyOf(WirdDay.dateOnly(clock))]!;

  setUp(() {
    clock = DateTime(2026, 12, 1, 9);
    repo = FakeWirdProgressRepo();
    activity = FakeListeningActivityRepo();
    reading = FakeQuranReadingRepo();
    DateTime now() => clock;
    cubit = WirdProgressCubit(
      GetWirdInsightsUseCase(repo, now: now),
      GetLastReadUseCase(reading),
      SaveWirdGoalsUseCase(repo, now: now),
      RecordListeningUseCase(repo, now: now),
      WatchQuranListeningUseCase(activity),
      WatchWirdChangesUseCase(repo),
      now: now,
    );
  });

  tearDown(() => cubit.close());

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('starts loading', () {
    expect(cubit.state, isA<WirdProgressLoading>());
  });

  group('start', () {
    test('loads the insights and where the reader stopped', () async {
      reading.lastRead = QuranLastRead(page: 42, savedAt: clock);

      await cubit.start();

      final state = cubit.state as WirdProgressLoaded;
      expect(state.insights.today.listenedSeconds, 0);
      expect(state.lastReadPage, 42);
      expect(state.isListening, isFalse);
    });

    test('has no last page before anything was read', () async {
      await cubit.start();

      expect((cubit.state as WirdProgressLoaded).lastReadPage, isNull);
    });

    test('fails the card when the first load fails', () async {
      repo.failWith = const UnexpectedFailure('boom');

      await cubit.start();

      expect(cubit.state, isA<WirdProgressFailed>());
    });

    test('keeps what is shown when a later load fails', () async {
      await cubit.start();

      repo.failWith = const UnexpectedFailure();
      await cubit.load();

      expect(cubit.state, isA<WirdProgressLoaded>());
    });

    test('is safe to call twice', () async {
      await cubit.start();
      await cubit.start();

      activity.controller.add(true);
      await settle();
      expect((cubit.state as WirdProgressLoaded).isListening, isTrue);
    });
  });

  group('listening', () {
    test('counts the time a recitation plays', () async {
      await cubit.start();

      activity.controller.add(true);
      await settle();
      clock = clock.add(const Duration(seconds: 95));
      activity.controller.add(false);
      await settle();

      expect(today().listenedSeconds, 95);
      final state = cubit.state as WirdProgressLoaded;
      expect(state.insights.today.listenedSeconds, 95);
      expect(state.isListening, isFalse);
    });

    test('writes what has passed on each flush, losing nothing', () async {
      await cubit.start();

      activity.controller.add(true);
      await settle();
      clock = clock.add(const Duration(milliseconds: 10500));
      await cubit.flush();
      clock = clock.add(const Duration(milliseconds: 10500));
      await cubit.flush();

      // 21 s in all: the half seconds are carried, not dropped.
      expect(today().listenedSeconds, 21);
    });

    test('does not lose the seconds of a write that failed', () async {
      await cubit.start();

      activity.controller.add(true);
      await settle();
      clock = clock.add(const Duration(seconds: 10));
      repo.failWith = const UnexpectedFailure();
      await cubit.flush();
      repo.failWith = null;
      clock = clock.add(const Duration(seconds: 10));
      await cubit.flush();

      expect(today().listenedSeconds, 20);
    });

    test('counts nothing while paused', () async {
      await cubit.start();

      activity.controller.add(true);
      await settle();
      clock = clock.add(const Duration(seconds: 30));
      activity.controller.add(false);
      await settle();
      clock = clock.add(const Duration(minutes: 20));
      await cubit.flush();

      expect(today().listenedSeconds, 30);
    });

    test('shows that it is listening while it plays', () async {
      await cubit.start();

      activity.controller.add(true);
      await settle();

      expect((cubit.state as WirdProgressLoaded).isListening, isTrue);
    });

    test('meets the goal after enough listening', () async {
      repo.goals = const WirdGoals(listeningMinutes: 5, readingPages: 1);
      await cubit.start();

      activity.controller.add(true);
      await settle();
      clock = clock.add(const Duration(minutes: 5));
      activity.controller.add(false);
      await settle();

      final state = cubit.state as WirdProgressLoaded;
      expect(state.insights.today.listeningMet, isTrue);
      expect(state.insights.currentStreak, 1);
    });
  });

  group('reading and goals', () {
    test('picks up a page recorded elsewhere', () async {
      await cubit.start();

      await RecordPageReadUseCase(repo, now: () => clock)(12);
      await settle();

      expect(
        (cubit.state as WirdProgressLoaded).insights.today.pagesRead,
        1,
      );
    });

    test('saves goals and reloads with them', () async {
      await cubit.start();

      final error = await cubit.saveGoals(
        const WirdGoals(listeningMinutes: 45, readingPages: 8),
      );
      await settle();

      expect(error, isNull);
      expect(
        (cubit.state as WirdProgressLoaded).insights.goals.listeningMinutes,
        45,
      );
    });

    test('reports goals that could not be saved', () async {
      await cubit.start();
      repo.failWith = const UnexpectedFailure('no space');

      final error = await cubit.saveGoals(WirdGoals.defaults);

      expect(error, 'no space');
    });
  });
}
