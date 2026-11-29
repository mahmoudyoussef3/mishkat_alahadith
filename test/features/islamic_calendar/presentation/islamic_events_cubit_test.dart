import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/usecases/get_islamic_events_use_case.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/presentation/logic/islamic_events/islamic_events_cubit.dart';

import '../islamic_calendar_fakes.dart';

void main() {
  late FakeIslamicCalendarRepo repo;
  late IslamicEventsCubit cubit;

  setUp(() {
    repo = FakeIslamicCalendarRepo();
    cubit = IslamicEventsCubit(GetIslamicEventsUseCase(repo));
  });

  tearDown(() => cubit.close());

  test('starts loading', () {
    expect(cubit.state, isA<IslamicEventsLoading>());
  });

  test('loads every event with the next one placed in time', () async {
    await cubit.load();

    final overview = (cubit.state as IslamicEventsLoaded).overview;
    expect(overview.events, hasLength(2));
    expect(overview.upcoming?.event.name, "Isra and Mi'raj");
    expect(overview.upcoming?.daysRemaining, 38);
  });

  test('shows a failure when nothing could be loaded', () async {
    repo.events = const ApiResult.failure(offline);

    await cubit.load();

    expect((cubit.state as IslamicEventsFailure).message, offline.message);
  });

  test('a failed refresh keeps the events shown', () async {
    await cubit.load();
    repo.events = const ApiResult.failure(offline);

    await cubit.load();

    expect(cubit.state, isA<IslamicEventsLoaded>());
  });

  test('retrying after a failure loads the events', () async {
    repo.events = const ApiResult.failure(offline);
    await cubit.load();
    repo.events = ApiResult.success(eventsCalendar());

    await cubit.load();

    expect(cubit.state, isA<IslamicEventsLoaded>());
  });
}
