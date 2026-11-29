import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/usecases/get_moon_use_case.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/usecases/get_upcoming_new_moons_use_case.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/presentation/logic/calendar_section.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/presentation/logic/moon_phases/moon_phases_cubit.dart';

import '../islamic_calendar_fakes.dart';

void main() {
  late FakeIslamicCalendarRepo repo;
  late MoonPhasesCubit cubit;

  setUp(() {
    repo = FakeIslamicCalendarRepo();
    cubit = MoonPhasesCubit(
      GetMoonUseCase(repo),
      GetUpcomingNewMoonsUseCase(repo),
      now: () => DateTime(2026, 11, 28, 22),
    );
  });

  tearDown(() => cubit.close());

  test('loads the moon right now and the next twelve new moons', () async {
    await cubit.load();

    expect(repo.moonDates.single, isNull);
    expect(repo.newMoonCounts.single, 12);
    expect(cubit.state.moon, isA<SectionLoaded>());
    expect(cubit.state.newMoons.dataOrNull, hasLength(1));
  });

  test('shows today in the picker until a day is picked', () {
    expect(cubit.state.shownDate, DateTime.utc(2026, 11, 28));
  });

  test('shows the moon on a day picked', () async {
    await cubit.load();

    await cubit.selectDate(DateTime(2027, 1, 1, 18));

    expect(repo.moonDates.last, DateTime.utc(2027, 1, 1));
    expect(cubit.state.selectedDate, DateTime.utc(2027, 1, 1));
  });

  test('goes back to right now', () async {
    await cubit.selectDate(DateTime(2027, 1, 1));

    await cubit.selectDate(null);

    expect(cubit.state.selectedDate, isNull);
    expect(repo.moonDates.last, isNull);
  });

  test('holds a picked day to the calendar span', () async {
    await cubit.selectDate(DateTime(2090, 1, 1));

    expect(repo.moonDates.single, DateTime.utc(2077, 11, 16));
  });

  test('the moon failing leaves the new moons shown', () async {
    repo.moon = const ApiResult.failure(offline);

    await cubit.load();

    expect(cubit.state.moon, isA<SectionFailure>());
    expect(cubit.state.newMoons, isA<SectionLoaded>());
  });

  test('the new moons failing shows their failure', () async {
    repo.newMoons = const ApiResult.failure(offline);

    await cubit.load();

    expect((cubit.state.newMoons as SectionFailure).message, offline.message);
  });

  test('only the latest day picked is shown', () async {
    final first = cubit.selectDate(DateTime(2027, 1, 1));
    final second = cubit.selectDate(DateTime(2027, 2, 1));
    await Future.wait([first, second]);

    expect(cubit.state.selectedDate, DateTime.utc(2027, 2, 1));
    expect(cubit.state.moon, isA<SectionLoaded>());
  });
}
