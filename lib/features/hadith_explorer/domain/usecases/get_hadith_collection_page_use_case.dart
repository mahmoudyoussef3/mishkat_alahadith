import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/hadith_collection_keys.dart';
import '../entities/hadith_page.dart';
import '../repos/hadith_explorer_repo.dart';

/// One page of a collection's hadiths, for browsing it in order.
class GetHadithCollectionPageUseCase {
  static const int defaultLimit = 30;
  static const int maxLimit = 100;

  final HadithExplorerRepo _repo;

  GetHadithCollectionPageUseCase(this._repo);

  /// Page [page] (from 1) of [collection], [limit] (held to 1–100) hadiths
  /// to a page. A key the service does not know fails without asking it.
  Future<ApiResult<HadithPage>> call(
    String collection, {
    required int page,
    int limit = defaultLimit,
  }) async {
    if (!HadithCollectionKeys.isKnown(collection)) {
      return const ApiResult.failure(UnexpectedFailure());
    }
    return _repo.getCollectionPage(
      collection: collection,
      page: page < 1 ? 1 : page,
      limit: limit.clamp(1, maxLimit),
    );
  }
}
