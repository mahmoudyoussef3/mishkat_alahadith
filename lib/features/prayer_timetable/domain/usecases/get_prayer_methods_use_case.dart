import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/prayer_methods_catalogue.dart';
import '../repos/prayer_timetable_repo.dart';

/// The calculation methods, madhabs and high-latitude rules to choose from.
class GetPrayerMethodsUseCase {
  final PrayerTimetableRepo _repo;

  GetPrayerMethodsUseCase(this._repo);

  Future<ApiResult<PrayerMethodsCatalogue>> call() =>
      _repo.getMethodsCatalogue();
}
