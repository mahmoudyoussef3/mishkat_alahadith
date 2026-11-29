import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/ramadan_timetable.dart';
import '../entities/timetable_context.dart';
import '../repos/prayer_timetable_repo.dart';

/// Suhoor and iftar for the Ramadan beginning in a Gregorian year.
class GetRamadanTimetableUseCase {
  /// The years the Umm al-Qura calendar the server uses covers.
  static const int firstYear = 1938;
  static const int lastYear = 2077;

  final PrayerTimetableRepo _repo;

  GetRamadanTimetableUseCase(this._repo);

  static bool isSupportedYear(int year) =>
      year >= firstYear && year <= lastYear;

  Future<ApiResult<RamadanTimetable>> call(
    TimetableContext context, {
    required int year,
    int? hijriYear,
  }) => _repo.getRamadan(context, year: year, hijriYear: hijriYear);
}
