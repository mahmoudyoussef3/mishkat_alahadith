import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/entities/date_conversion.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/entities/hijri_date.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/entities/hijri_months.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/usecases/get_hijri_year_overview_use_case.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/usecases/get_today_hijri_use_case.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/presentation/logic/hijri_months/hijri_months_cubit.dart';

import '../islamic_calendar_fakes.dart';

void main() {
  late FakeIslamicCalendarRepo repo;
  late HijriMonthsCubit cubit;

  setUp(() {
    repo = FakeIslamicCalendarRepo();
    cubit = HijriMonthsCubit(
      GetTodayHijriUseCase(repo),
      GetHijriYearOverviewUseCase(repo),
    );
  });

  tearDown(() => cubit.close());

  test('opens on the current Hijri year', () async {
    await cubit.load();

    expect(repo.yearsAsked.single, 1448);
    expect(cubit.state, isA<HijriMonthsLoaded>());
    expect(cubit.state.year, 1448);
  });

  test('marks the current month in the current year', () async {
    await cubit.load();

    expect((cubit.state as HijriMonthsLoaded).currentMonth, 6);
  });

  test('asks for the service current year when today is unknown', () async {
    repo.today = const ApiResult.failure(offline);

    await cubit.load();

    expect(repo.yearsAsked.single, isNull);
    expect(cubit.state, isA<HijriMonthsLoaded>());
  });

  test('steps to the next year', () async {
    await cubit.load();

    await cubit.nextYear();

    expect(repo.yearsAsked.last, 1449);
  });

  test('steps to the previous year', () async {
    await cubit.load();

    await cubit.previousYear();

    expect(repo.yearsAsked.last, 1447);
  });

  test('shows a failure with the year it was for', () async {
    repo.yearCalendar = const ApiResult.failure(offline);

    await cubit.load();

    final state = cubit.state as HijriMonthsFailure;
    expect(state.message, offline.message);
    expect(state.year, 1448);
  });

  test('retries the year that failed', () async {
    repo.yearCalendar = const ApiResult.failure(offline);
    await cubit.load();
    repo.yearCalendar = const ApiResult.success(year1448);

    await cubit.retry();

    expect(repo.yearsAsked, [1448, 1448]);
    expect(cubit.state, isA<HijriMonthsLoaded>());
  });

  test('does not step past 1500', () async {
    repo.today = ApiResult.success(
      DateConversion(
        gregorian: DateTime.utc(2077, 1, 1),
        hijri: const HijriDate(year: 1500, month: 1, day: 1),
      ),
    );
    repo.yearCalendar = const ApiResult.success(
      HijriYearCalendar(hijriYear: 1500, totalDays: 354, months: []),
    );
    await cubit.load();

    await cubit.nextYear();

    expect(repo.yearsAsked, [1500]);
  });

  test('shows loading for the year being fetched', () async {
    final states = <HijriMonthsState>[];
    final subscription = cubit.stream.listen(states.add);

    await cubit.load();
    await subscription.cancel();

    expect(
      states.whereType<HijriMonthsLoading>().map((state) => state.year),
      contains(1448),
    );
  });
}
