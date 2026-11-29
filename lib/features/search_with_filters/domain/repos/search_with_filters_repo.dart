import 'package:mishkat_almasabih/core/networking/api_result.dart';
import 'package:mishkat_almasabih/core/domain/entities/chapter_hadith.dart';

import '../entities/hadith_search_filters.dart';

/// UmmahAPI: ALREADY IMPLEMENTED here (Arabic search on the app's own
/// backend) — the counterpart of `GET /api/hadith/search`. English hadith
/// search lives in `features/hadith_explorer`.
abstract class SearchWithFiltersRepo {
  Future<List<ChapterHadith>?> getCachedResults(HadithSearchFilters filters);

  Future<ApiResult<List<ChapterHadith>>> search(HadithSearchFilters filters);
}
