import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/calendar_range.dart';
import '../entities/moon.dart';
import '../repos/islamic_calendar_repo.dart';

/// The next new moons, each with the month its crescent starts.
class GetUpcomingNewMoonsUseCase {
  static const int defaultCount = 12;

  final IslamicCalendarRepo _repo;

  GetUpcomingNewMoonsUseCase(this._repo);

  /// [count] is held to 1–24, the range the service answers.
  Future<ApiResult<List<NewMoon>>> call({int count = defaultCount}) => _repo
      .getNewMoons(count: count.clamp(1, IslamicCalendarRange.maxNewMoons));
}
