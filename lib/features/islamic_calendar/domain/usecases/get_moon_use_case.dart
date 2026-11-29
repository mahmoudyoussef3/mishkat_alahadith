import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/moon.dart';
import '../repos/islamic_calendar_repo.dart';

/// The moon on a day, or right now when no day is given.
class GetMoonUseCase {
  final IslamicCalendarRepo _repo;

  GetMoonUseCase(this._repo);

  Future<ApiResult<MoonSnapshot>> call({DateTime? date}) =>
      _repo.getMoon(date: date);
}
