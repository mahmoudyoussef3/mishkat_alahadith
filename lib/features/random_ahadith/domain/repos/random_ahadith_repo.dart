import 'package:mishkat_almasabih/core/domain/entities/explained_hadith.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

/// UmmahAPI: ALREADY IMPLEMENTED here, from the app's own hadith backend —
/// the counterpart of `GET /api/hadith/random`. The UmmahAPI collections,
/// with English translations, live in `features/hadith_explorer`.
abstract class RandomAhadithRepo {
  Future<ApiResult<List<ExplainedHadith>>> getRandomAhadith();

  /// The last selection fetched, however old; null when none was.
  Future<List<ExplainedHadith>?> getCachedRandomAhadith();
}
