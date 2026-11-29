import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/entities/ramadan_timetable.dart';
import 'package:mishkat_almasabih/features/prayer_timetable/domain/usecases/get_upcoming_ramadan_use_case.dart';

import '../prayer_timetable_fakes.dart';

void main() {
  late FakePrayerTimetableRepo repo;
  late GetUpcomingRamadanUseCase upcoming;

  /// Ramadan of 2026, 2027, and the two of 2030 and the one of 2031.
  final ramadans = <(int, int?), RamadanTimetable>{
    (2026, null): ramadanOf(year: 2026, hijriYear: 1447, start: DateTime(2026, 2, 18)),
    (2027, null): ramadanOf(year: 2027, hijriYear: 1448, start: DateTime(2027, 2, 8)),
  };
  final twoIn2030 = [
    RamadanOccurrence(hijriYear: 1451, start: DateTime(2030, 1, 5)),
    RamadanOccurrence(hijriYear: 1452, start: DateTime(2030, 12, 26)),
  ];
  ramadans[(2030, null)] = ramadanOf(
    year: 2030,
    hijriYear: 1451,
    start: DateTime(2030, 1, 5),
    length: 30,
    occurrences: twoIn2030,
  );
  ramadans[(2030, 1452)] = ramadanOf(
    year: 2030,
    hijriYear: 1452,
    start: DateTime(2030, 12, 26),
    occurrences: twoIn2030,
  );
  ramadans[(2031, null)] = ramadanOf(
    year: 2031,
    hijriYear: 1453,
    start: DateTime(2031, 12, 15),
  );

  setUp(() {
    repo = FakePrayerTimetableRepo()
      ..ramadan =
          (year, hijriYear) async => ApiResult.success(ramadans[(year, hijriYear)]!);
    upcoming = GetUpcomingRamadanUseCase(repo);
  });

  Future<RamadanTimetable> on(DateTime today) async =>
      (await upcoming(cairoContext, today) as ApiSuccess<RamadanTimetable>).data;

  test('before this year\'s Ramadan it is the one to come', () async {
    final ramadan = await on(DateTime(2027, 1, 20));

    expect(ramadan.hijriYear, 1448);
  });

  test('during Ramadan it is the current one', () async {
    final ramadan = await on(DateTime(2026, 3, 1));

    expect(ramadan.hijriYear, 1447);
    expect(repo.ramadanRequests, [(2026, null)]);
  });

  test('once this year\'s has ended it is next year\'s', () async {
    final ramadan = await on(DateTime(2026, 11, 28));

    expect(ramadan.hijriYear, 1448);
    expect(repo.ramadanRequests, [(2026, null), (2027, null)]);
  });

  test('a second Ramadan later in the year comes before next year\'s', () async {
    final ramadan = await on(DateTime(2030, 6, 1));

    expect(ramadan.hijriYear, 1452);
    expect(repo.ramadanRequests.last, (2030, 1452));
  });

  test('in January a Ramadan begun in December is the current one', () async {
    final ramadan = await on(DateTime(2031, 1, 10));

    expect(ramadan.hijriYear, 1452);
    expect(ramadan.year, 2030);
  });

  test('a failure is passed on', () async {
    repo.ramadan = (_, _) async => const ApiResult.failure(NetworkFailure());

    final result = await upcoming(cairoContext, DateTime(2026, 11, 28));

    expect(result, isA<ApiFailure<RamadanTimetable>>());
  });
}
