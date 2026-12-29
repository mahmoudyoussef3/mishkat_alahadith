import 'package:mishkat_almasabih/core/domain/entities/explained_hadith.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../repos/daily_hadith_repo.dart';

/// The hadith featured on a given day, as its notification showed it; the
/// one shown as today's once that day is no longer planned.
class GetDailyHadithForDayUseCase {
  final DailyHadithRepo _repo;

  GetDailyHadithForDayUseCase(this._repo);

  Future<ExplainedHadith?> call(DateTime day) async {
    if (await _repo.getPlannedDays() case ApiSuccess(:final data)) {
      for (final planned in data) {
        if (planned.day == DateTime(day.year, day.month, day.day)) {
          return planned.hadith;
        }
      }
    }
    return _repo.getSavedHadith();
  }
}
