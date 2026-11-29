import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/quran_ayah.dart';
import '../entities/quran_surah.dart';
import '../entities/tajweed_info.dart';

/// UmmahAPI: ALREADY IMPLEMENTED here, from the bundled mushaf, offline —
/// the equivalents of `GET /api/quran/surahs`, `/api/quran/page/{n}`,
/// `/api/quran/juz/{n}` and the Arabic side of `/api/quran/search`. The
/// UmmahAPI versions (with translations) live in `features/quran_hub`.
///
/// The bundled mushaf text: surahs, ayahs and their tajweed.
abstract class QuranRepo {
  Future<ApiResult<List<QuranSurah>>> getSurahs();

  Future<ApiResult<List<QuranAyah>>> getAllAyahs();

  Future<ApiResult<List<QuranAyah>>> getPageAyahs(int page);

  Future<ApiResult<QuranAyah>> getAyah(int ayahId);

  Future<ApiResult<List<TajweedSegment>>> getAyahTajweed(
    int ayahId, {
    required bool includeNaturalMadd,
  });

  /// Most frequent rule first.
  Future<ApiResult<List<TajweedRuleCount>>> getPageTajweedCounts(
    int page, {
    required bool includeNaturalMadd,
  });
}
