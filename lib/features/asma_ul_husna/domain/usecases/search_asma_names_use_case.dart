import 'package:mishkat_almasabih/core/helpers/arabic_text_fold.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/asma_name.dart';
import '../entities/asma_search_results.dart';
import '../repos/asma_ul_husna_repo.dart';

/// Searches the names in English or in Arabic.
///
/// The service matches Arabic only as written with every haraka, so an
/// Arabic query is matched here against the 99 names instead, harakat and
/// letter variants aside: «الرحمن» finds «الرَّحْمٰنُ». A Latin query goes to
/// the service, which reads meanings and transliterations.
class SearchAsmaNamesUseCase {
  static const int minQueryLength = 2;
  static const int maxQueryLength = 80;

  static final RegExp _arabicLetter = RegExp(r'[ء-يٱ-ۓ]');

  final AsmaUlHusnaRepo _repo;

  SearchAsmaNamesUseCase(this._repo);

  /// Whether [query] is long enough to search on.
  bool canSearch(String query) => _clean(query).length >= minQueryLength;

  Future<ApiResult<AsmaSearchResults>> call(String query) async {
    final cleaned = _clean(query);
    if (cleaned.length < minQueryLength) {
      return ApiResult.success(AsmaSearchResults(query: cleaned, names: const []));
    }
    if (!_arabicLetter.hasMatch(cleaned)) return _repo.searchNames(cleaned);

    final all = await _repo.getAllNames();
    switch (all) {
      case ApiFailure(:final failure):
        return ApiResult.failure(failure);
      case ApiSuccess(:final data):
        final needle = ArabicTextFold.foldSpelling(cleaned);
        return ApiResult.success(
          AsmaSearchResults(
            query: cleaned,
            names: [
              for (final name in data.names)
                if (_matches(name, needle)) name,
            ],
          ),
        );
    }
  }

  static bool _matches(AsmaName name, String needle) =>
      ArabicTextFold.foldSpelling(name.arabic).contains(needle);

  static String _clean(String query) {
    final trimmed = query.trim();
    return trimmed.length <= maxQueryLength
        ? trimmed
        : trimmed.substring(0, maxQueryLength).trimRight();
  }
}
