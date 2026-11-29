import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/usecases/get_islamic_events_use_case.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/usecases/get_moon_use_case.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/usecases/get_today_hijri_use_case.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/presentation/logic/calendar_home/islamic_calendar_home_cubit.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/presentation/logic/calendar_section.dart';

import '../islamic_calendar_fakes.dart';

void main() {
  late FakeIslamicCalendarRepo repo;
  late IslamicCalendarHomeCubit cubit;

  setUp(() {
    repo = FakeIslamicCalendarRepo();
    cubit = IslamicCalendarHomeCubit(
      GetTodayHijriUseCase(repo),
      GetMoonUseCase(repo),
      GetIslamicEventsUseCase(repo),
    );
  });

  tearDown(() => cubit.close());

  test('starts with every card loading', () {
    expect(cubit.state.today, isA<SectionLoading>());
    expect(cubit.state.moon, isA<SectionLoading>());
    expect(cubit.state.events, isA<SectionLoading>());
  });

  test('loads today, the moon right now and the next event', () async {
    await cubit.load();

    expect(cubit.state.today.dataOrNull?.hijri, today1448);
    expect(cubit.state.moon.dataOrNull?.illuminationPct, 84.7);
    expect(cubit.state.events.dataOrNull?.upcoming?.daysRemaining, 38);
    expect(repo.moonDates.single, isNull);
  });

  test('a card that fails shows its failure while the others load', () async {
    repo.moon = const ApiResult.failure(offline);

    await cubit.load();

    expect(cubit.state.moon, isA<SectionFailure>());
    expect((cubit.state.moon as SectionFailure).message, offline.message);
    expect(cubit.state.today, isA<SectionLoaded>());
  });

  test('retrying a card loads it again', () async {
    repo.today = const ApiResult.failure(offline);
    await cubit.load();
    repo.today = ApiResult.success(todayConversion);

    await cubit.loadToday();

    expect(cubit.state.today, isA<SectionLoaded>());
  });

  test('a failed refresh keeps the card shown', () async {
    await cubit.load();
    repo.events = const ApiResult.failure(offline);

    await cubit.loadEvents();

    expect(cubit.state.events, isA<SectionLoaded>());
  });

  test('a refresh does not flash a loaded card back to loading', () async {
    await cubit.load();
    final states = <IslamicCalendarHomeState>[];
    final subscription = cubit.stream.listen(states.add);

    await cubit.loadMoon();
    await subscription.cancel();

    expect(states.every((state) => state.moon is SectionLoaded), isTrue);
  });
}
