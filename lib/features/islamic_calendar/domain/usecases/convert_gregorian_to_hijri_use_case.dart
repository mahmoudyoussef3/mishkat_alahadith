import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/date_conversion.dart';
import '../repos/islamic_calendar_repo.dart';

/// A Gregorian day in the Hijri calendar, cross-checked against the moon
/// service; the cross-check is left out when it fails.
class ConvertGregorianToHijriUseCase {
  final IslamicCalendarRepo _repo;

  ConvertGregorianToHijriUseCase(this._repo);

  Future<ApiResult<ConversionResult>> call(DateTime date) async {
    final (calendar, astronomical) =
        await (
          _repo.hijriFromGregorian(date),
          _repo.astronomicalHijri(date),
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
