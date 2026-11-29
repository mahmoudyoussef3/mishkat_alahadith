import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/date_conversion.dart';
import '../repos/islamic_calendar_repo.dart';

/// Today in both calendars, in the device's time zone.
class GetTodayHijriUseCase {
  final IslamicCalendarRepo _repo;

  GetTodayHijriUseCase(this._repo);

  Future<ApiResult<DateConversion>> call() => _repo.getTodayHijri();
}
