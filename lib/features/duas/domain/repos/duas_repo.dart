import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/dua_category.dart';
import '../entities/dua_category_duas.dart';
import '../entities/dua_collection.dart';
import '../entities/dua_detail.dart';
import '../entities/dua_search_results.dart';

/// The duas of UmmahAPI: 127 supplications in 27 categories.
abstract class DuasRepo {
  /// Every dua with the categories.
  Future<ApiResult<DuaCollection>> getAllDuas();

  /// The categories with how many duas each holds.
  Future<ApiResult<List<DuaCategory>>> getCategories();

  /// A dua picked at random, never kept on the device.
  Future<ApiResult<DuaDetail>> getRandomDua();

  /// The duas whose title, translation, transliteration or category
  /// matches [query]; the service reads Latin text only.
  Future<ApiResult<DuaSearchResults>> searchDuas(String query);

  /// The duas under [categoryId]; none for a category the service does not
  /// know.
  Future<ApiResult<DuaCategoryDuas>> getCategoryDuas(String categoryId);

  /// The dua numbered [id], or null when there is none.
  Future<ApiResult<DuaDetail?>> getDua(int id);
}
