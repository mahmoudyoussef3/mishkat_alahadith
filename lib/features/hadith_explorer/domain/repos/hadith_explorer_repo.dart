import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/hadith_collections_overview.dart';
import '../entities/hadith_page.dart';
import '../entities/hadith_search_result.dart';
import '../entities/ummah_hadith.dart';

/// UmmahAPI's hadith service: ten collections in Arabic and English.
abstract class HadithExplorerRepo {
  Future<ApiResult<HadithCollectionsOverview>> getCollections();

  /// A hadith picked at random, from [collection] when given.
  Future<ApiResult<UmmahHadith>> getRandomHadith({String? collection});

  /// Hadiths whose English text matches [query], at most [limit] of them,
  /// in [collection] when given.
  Future<ApiResult<HadithSearchResult>> searchHadiths({
    required String query,
    String? collection,
    required int limit,
  });

  /// Page [page] (from 1) of [collection], [limit] hadiths to a page.
  Future<ApiResult<HadithPage>> getCollectionPage({
    required String collection,
    required int page,
    required int limit,
  });

  /// The hadith numbered [number] in [collection]; null when the collection
  /// has none with that number.
  Future<ApiResult<UmmahHadith?>> getHadith({
    required String collection,
    required String number,
  });
}
