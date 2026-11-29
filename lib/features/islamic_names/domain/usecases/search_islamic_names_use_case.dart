import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/names_page.dart';
import '../repos/islamic_names_repo.dart';

/// Names matching a search term, in transliteration, Arabic, meaning or note.
class SearchIslamicNamesUseCase {
  static const int minLength = 2;
  static const int maxLength = 60;

  /// The most results the API returns.
  static const int maxResults = 50;

  final IslamicNamesRepo _repo;

  const SearchIslamicNamesUseCase(this._repo);

  /// Whether [query] is worth sending: a single letter matches nearly every
  /// name.
  bool canSearch(String query) {
    final length = query.trim().length;
    return length >= minLength && length <= maxLength;
  }

  /// Nothing is asked for a query [canSearch] refuses.
  Future<ApiResult<NamesSearchResult>> call(String query) async {
    final trimmed = query.trim();
    if (!canSearch(trimmed)) {
      return const ApiResult.success(NamesSearchResult.empty);
    }
    return _repo.searchNames(trimmed, limit: maxResults);
  }
}
