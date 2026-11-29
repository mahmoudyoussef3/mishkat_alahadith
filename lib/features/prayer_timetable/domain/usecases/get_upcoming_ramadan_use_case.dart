import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/ramadan_timetable.dart';
import '../entities/timetable_context.dart';
import '../repos/prayer_timetable_repo.dart';
import 'get_ramadan_timetable_use_case.dart';

/// The Ramadan under way on a day, or else the next one to come.
///
/// A Ramadan may begin in late December (as in 2030), so in January the
/// one that began the year before is checked first.
class GetUpcomingRamadanUseCase {
  final PrayerTimetableRepo _repo;

  GetUpcomingRamadanUseCase(this._repo);

  Future<ApiResult<RamadanTimetable>> call(
    TimetableContext context,
    DateTime today,
  ) async {
    final day = DateTime(today.year, today.month, today.day);
    final year = day.year.clamp(
      GetRamadanTimetableUseCase.firstYear,
      GetRamadanTimetableUseCase.lastYear,
    );

    if (day.month == DateTime.january &&
        year == day.year &&
        year > GetRamadanTimetableUseCase.firstYear) {
      final previous = await _lastOfYear(context, year - 1);
      if (previous case ApiSuccess(:final data) when !data.hasEndedBy(day)) {
        return previous;
      }
    }

    final first = await _repo.getRamadan(context, year: year);
    if (first is! ApiSuccess<RamadanTimetable>) return first;
    if (!first.data.hasEndedBy(day)) return first;

    final later = _laterThan(first.data);
    if (later != null) {
      final second = await _repo.getRamadan(
        context,
        year: year,
        hijriYear: later.hijriYear,
      );
      if (second case ApiSuccess(:final data) when !data.hasEndedBy(day)) {
        return second;
      }
    }

    if (year >= GetRamadanTimetableUseCase.lastYear) return first;
    return _repo.getRamadan(context, year: year + 1);
  }

  /// The last Ramadan beginning in [year].
  Future<ApiResult<RamadanTimetable>> _lastOfYear(
    TimetableContext context,
    int year,
  ) async {
    final first = await _repo.getRamadan(context, year: year);
    if (first is! ApiSuccess<RamadanTimetable>) return first;
    final later = _laterThan(first.data);
    if (later == null) return first;
    return _repo.getRamadan(context, year: year, hijriYear: later.hijriYear);
  }

  /// The Ramadan beginning in the same year after [timetable]'s, if any.
  static RamadanOccurrence? _laterThan(RamadanTimetable timetable) {
    for (final occurrence in timetable.ramadansInYear) {
      if (occurrence.hijriYear > timetable.hijriYear) return occurrence;
    }
    return null;
  }
}
