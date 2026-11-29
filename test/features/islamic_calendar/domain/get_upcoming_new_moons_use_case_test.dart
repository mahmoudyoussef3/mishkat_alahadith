import 'package:flutter_test/flutter_test.dart';
import 'package:mishkat_almasabih/features/islamic_calendar/domain/usecases/get_upcoming_new_moons_use_case.dart';

import '../islamic_calendar_fakes.dart';

void main() {
  late FakeIslamicCalendarRepo repo;

  setUp(() => repo = FakeIslamicCalendarRepo());

  test('asks for twelve new moons by default', () async {
    await GetUpcomingNewMoonsUseCase(repo)();

    expect(repo.newMoonCounts.single, 12);
  });

  test('holds the count to what the service answers', () async {
    await GetUpcomingNewMoonsUseCase(repo)(count: 40);

    expect(repo.newMoonCounts.single, 24);
  });
}
