import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/monthly_timetable.dart';
import '../entities/timetable_context.dart';
import '../repos/prayer_timetable_repo.dart';

/// Every day of a Gregorian month.
class GetMonthlyTimetableUseCase {
  final PrayerTimetableRepo _repo;

  GetMonthlyTimetableUseCase(this._repo);

  /// [month] may run past either end of the year (0 is last December,
  /// 13 next January); it is carried into the year.
  Future<ApiResult<MonthlyTimetable>> call(
    TimetableContext context, {
    required int year,
    required int month,
  }) {
    final first = DateTime(year, month);
    return _repo.getMonth(context, year: first.year, month: first.month);
  }
}
