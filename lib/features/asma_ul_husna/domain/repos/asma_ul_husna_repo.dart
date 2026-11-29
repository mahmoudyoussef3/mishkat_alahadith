import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/asma_daily_names.dart';
import '../entities/asma_name_detail.dart';
import '../entities/asma_random_name.dart';
import '../entities/asma_search_results.dart';
import '../entities/asma_ul_husna.dart';

/// The 99 Names of Allah from UmmahAPI.
abstract class AsmaUlHusnaRepo {
  /// All 99 names with the titles, description and hadith.
  Future<ApiResult<AsmaUlHusna>> getAllNames();

  /// The name numbered [number], 1 to 99.
  Future<ApiResult<AsmaNameDetail>> getName(int number);

  /// A name picked at random, never kept on the device.
  Future<ApiResult<AsmaRandomName>> getRandomName();

  /// The names whose meaning or transliteration matches [query]; the
  /// service reads Latin text, and Arabic only as written with harakat.
  Future<ApiResult<AsmaSearchResults>> searchNames(String query);

  /// The names set for [day], 1 (Monday) to 7 (Sunday).
  Future<ApiResult<AsmaDailyNames>> getDailyNames(int day);
}
