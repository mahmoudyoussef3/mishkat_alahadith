import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/hijri_months.dart';
import '../repos/islamic_calendar_repo.dart';

/// A Hijri year month by month: each month's real length that year, with
/// what the month is known for. Without the significances the months are
/// still shown, without them.
class GetHijriYearOverviewUseCase {
  final IslamicCalendarRepo _repo;

  GetHijriYearOverviewUseCase(this._repo);

  /// [year] null is the current Hijri year.
  Future<ApiResult<HijriYearOverview>> call({int? year}) async {
    final (calendar, months) =
        await (
          _repo.getHijriYearCalendar(year: year),
          _repo.getIslamicMonths(),
        ).wait;
    return switch (calendar) {
      ApiFailure(:final failure) => ApiResult.failure(failure),
      ApiSuccess(:final data) => ApiResult.success(
        merge(data, switch (months) {
          ApiSuccess(:final data) => data,
          ApiFailure() => const [],
        }),
      ),
    };
  }

  /// [calendar]'s months, each with the significance of the month of the
  /// same number in [months].
  static HijriYearOverview merge(
    HijriYearCalendar calendar,
    List<IslamicMonth> months,
  ) {
    final byNumber = {for (final month in months) month.number: month};
    return HijriYearOverview(
      hijriYear: calendar.hijriYear,
      totalDays: calendar.totalDays,
      months: [
        for (final month in calendar.months)
          _details(month, byNumber[month.number]),
      ],
    );
  }

  static HijriMonthDetails _details(HijriYearMonth month, IslamicMonth? info) {
    final significance = info?.significance;
    return HijriMonthDetails(
      number: month.number,
      nameArabic:
          month.nameArabic.isNotEmpty
              ? month.nameArabic
              : (info?.nameArabic ?? ''),
      nameEnglish: month.name,
      days: month.days,
      isSacred: month.isSacred,
      significance:
          significance != null && significance.isNotEmpty
              ? significance
              : month.note,
    );
  }
}
