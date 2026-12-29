import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/quran_wird/data/datasources/wird_progress_local_datasource.dart';
import 'package:mishkat_almasabih/features/quran_wird/data/repos/wird_progress_repo_impl.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/entities/wird_day.dart';
import 'package:mishkat_almasabih/features/quran_wird/domain/entities/wird_goals.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _now = DateTime(2026, 12, 1, 10);
final _today = WirdDay.dateOnly(_now);

WirdProgressRepoImpl _repo() =>
    WirdProgressRepoImpl(WirdProgressLocalDataSource(now: () => _now));

T _ok<T>(ApiResult<T> result) =>
    result.when(success: (data) => data, failure: (f) => fail('failed: $f'));

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('goals', () {
    test('are the defaults until the reader chooses', () async {
      expect(_ok(await _repo().getGoals()), WirdGoals.defaults);
    });

    test('are kept', () async {
      final repo = _repo();

      await repo.saveGoals(
        const WirdGoals(listeningMinutes: 30, readingPages: 5),
      );

      expect(
        _ok(await _repo().getGoals()),
        const WirdGoals(listeningMinutes: 30, readingPages: 5),
      );
    });

    test('read back within their limits when storage holds nonsense', () async {
      SharedPreferences.setMockInitialValues({
        'wird_goal_listening_minutes': 99999,
        'wird_goal_reading_pages': -4,
      });

      final goals = _ok(await _repo().getGoals());

      expect(goals.listeningMinutes, WirdGoals.maxListeningMinutes);
      expect(goals.readingPages, WirdGoals.minReadingPages);
    });
  });

  group('days', () {
    test('start empty and are written from an empty day', () async {
      final repo = _repo();

      await repo.updateDay(_now, (day) => day.addListening(40, WirdGoals.defaults));

      final days = _ok(await repo.getDays());
      expect(days, hasLength(1));
      expect(days.single.date, _today);
      expect(days.single.listenedSeconds, 40);
      expect(days.single.goals, WirdGoals.defaults);
    });

    test('keep pages and the goals they were written under', () async {
      final repo = _repo();
      const goals = WirdGoals(listeningMinutes: 20, readingPages: 4);

      await repo.updateDay(_now, (day) => day.addPage(9, goals));
      await repo.updateDay(_now, (day) => day.addPage(4, goals));

      final day = _ok(await repo.getDays()).single;
      expect(day.pagesRead, [4, 9]);
      expect(day.goals, goals);
    });

    test('concurrent updates each see the one before', () async {
      final repo = _repo();

      await Future.wait([
        for (var i = 0; i < 20; i++)
          repo.updateDay(_now, (day) => day.addListening(10, WirdGoals.defaults)),
      ]);

      expect(_ok(await repo.getDays()).single.listenedSeconds, 200);
    });

    test('announce each write', () async {
      final repo = _repo();
      var changes = 0;
      final subscription = repo.changes.listen((_) => changes++);
      addTearDown(subscription.cancel);

      await repo.updateDay(_now, (day) => day);
      await repo.saveGoals(WirdGoals.defaults);
      await Future<void>.delayed(Duration.zero);

      expect(changes, 2);
    });

    test('skip an entry that is damaged', () async {
      SharedPreferences.setMockInitialValues({
        'wird_day_2026-11-30': 'not json',
        'wird_day_2026-11-29': '{"l": "many", "p": []}',
        'wird_day_2026-11-28': '{"l": 60, "p": [1, 2]}',
      });

      final days = _ok(await _repo().getDays());

      expect(days, hasLength(1));
      expect(days.single.listenedSeconds, 60);
      expect(days.single.pagesRead, [1, 2]);
      expect(days.single.goals, isNull);
    });

    test('are replaced when the stored one is damaged', () async {
      SharedPreferences.setMockInitialValues({'wird_day_2026-12-01': '{{{'});
      final repo = _repo();

      final result = await repo.updateDay(
        _now,
        (day) => day.addListening(5, WirdGoals.defaults),
      );

      expect(result, isA<ApiSuccess<void>>());
      expect(_ok(await repo.getDays()).single.listenedSeconds, 5);
    });

    test('kept under a key that is not a date are dropped', () async {
      SharedPreferences.setMockInitialValues({
        'wird_day_abc': '{"l": 60, "p": []}',
        'wird_day_2026-11-30': '{"l": 90, "p": []}',
      });

      final days = _ok(await _repo().getDays());

      expect(days.map((d) => d.listenedSeconds), [90]);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey('wird_day_abc'), isFalse);
    });

    test('older than the retention are dropped', () async {
      SharedPreferences.setMockInitialValues({
        'wird_day_2024-01-01': '{"l": 60, "p": []}',
        'wird_day_2026-11-30': '{"l": 90, "p": []}',
      });

      final days = _ok(await _repo().getDays());

      expect(days.map((d) => d.listenedSeconds), [90]);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.containsKey('wird_day_2024-01-01'), isFalse);
    });
  });
}
