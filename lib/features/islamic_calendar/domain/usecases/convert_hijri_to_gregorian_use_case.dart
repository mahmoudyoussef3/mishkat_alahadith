import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/date_conversion.dart';
import '../repos/islamic_calendar_repo.dart';

/// A Hijri day in the Gregorian calendar, cross-checked against the moon
/// service; the cross-check is left out when it fails.
///
/// A day the month does not have fails with a
/// `ServerFailure(statusCode: 400)`.
class ConvertHijriToGregorianUseCase {
  final IslamicCalendarRepo _repo;

  ConvertHijriToGregorianUseCase(this._repo);

  Future<ApiResult<ConversionResult>> call({
    required int year,
    required int month,
    required int day,
  }) async {
    final (calendar, astronomical) =
        await (
          _repo.gregorianFromHijri(year: year, month: month, day: day),
          _repo.astronomicalGregorian(year: year, month: month, day: day),
        ).wait;
    return switch (calendar) {
      ApiFailure(:final failure) => ApiResult.failure(failure),
      ApiSuccess(:final data) => ApiResult.success(
        ConversionResult(
          calendar: data,
          astronomical: switch (astronomical) {
            ApiSuccess(:final data) => data,
            ApiFailure() => null,
          },
        ),
      ),
    };
  }
}
