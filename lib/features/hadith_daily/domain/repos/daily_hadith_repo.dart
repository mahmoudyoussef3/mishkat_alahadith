import 'package:mishkat_almasabih/core/domain/entities/explained_hadith.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/daily_hadith.dart';

abstract class DailyHadithRepo {
  /// The hadith shown as today's, on Home and on the home screen widget.
  Future<ExplainedHadith?> getSavedHadith();

  Future<ApiResult<ExplainedHadith>> fetchAndSaveHadith(String id);

  /// A new selection of hadiths from the app's own backend, as many as it
  /// sends at once.
  Future<ApiResult<List<ExplainedHadith>>> fetchRandomAhadith();

  /// The days already given a hadith, in order. Days now past may be among
  /// them.
  Future<ApiResult<List<DailyHadith>>> getPlannedDays();

  /// Replaces the planned days with [days].
  Future<ApiResult<void>> savePlannedDays(List<DailyHadith> days);

  /// Makes [hadith] the one shown as today's: on Home and on the home screen
  /// widget.
  Future<ApiResult<void>> showAsToday(ExplainedHadith hadith);
}
