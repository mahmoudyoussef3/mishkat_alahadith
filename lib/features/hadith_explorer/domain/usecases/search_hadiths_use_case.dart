import 'package:mishkat_almasabih/core/errors/failures.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/hadith_collection_keys.dart';
import '../entities/hadith_search_result.dart';
import '../repos/hadith_explorer_repo.dart';

/// Searches the English text of the hadiths.
class SearchHadithsUseCase {
  static const int defaultLimit = 25;
  static const int maxLimit = 100;

  /// Longer queries are cut to this many characters (Unicode code points).
  static const int maxQueryLength = 100;

  final HadithExplorerRepo _repo;

  SearchHadithsUseCase(this._repo);

  /// Hadiths matching [query], in [collection] when given, at most [limit]
  /// (held to 1–100) of them.
  ///
  /// The query is trimmed and its runs of spaces collapsed; a blank one
  /// finds nothing without asking the service, and a collection key it
  /// does not know fails the same way.
  Future<ApiResult<HadithSearchResult>> call(
    String query, {
    String? collection,
    int limit = defaultLimit,
  }) async {
    if (collection != null && !HadithCollectionKeys.isKnown(collection)) {
      return const ApiResult.failure(UnexpectedFailure());
    }
    var text = query.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (text.isEmpty) {
      return ApiResult.success(
        HadithSearchResult.empty(text, collection: collection),
      );
    }
    final characters = text.runes;
    if (characters.length > maxQueryLength) {
      // Cut by character, never inside a surrogate pair such as an emoji.
      text = String.fromCharCodes(characters.take(maxQueryLength)).trimRight();
    }
    return _repo.searchHadiths(
      query: text,
      collection: collection,
      limit: limit.clamp(1, maxLimit),
    );
  }
}
