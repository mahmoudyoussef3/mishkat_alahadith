import 'package:mishkat_almasabih/core/helpers/arabic_text_fold.dart';
import 'package:mishkat_almasabih/core/networking/api_result.dart';

import '../entities/dua.dart';
import '../entities/dua_search_results.dart';
import '../repos/duas_repo.dart';

/// Searches the duas in English or in Arabic.
///
/// The service searches the Latin fields only (title, translation,
/// transliteration, category), so an Arabic query is matched here against
/// the Arabic text of every dua instead, harakat and letter variants aside:
/// «اللهم» finds «اللَّهُمَّ».
class SearchDuasUseCase {
  static const int minQueryLength = 2;
  static const int maxQueryLength = 80;

  static final RegExp _arabicLetter = RegExp(r'[ء-يٱ-ۓ]');

  final DuasRepo _repo;

  /// The Arabic text of every dua, folded once for matching.
  List<({Dua dua, String folded})>? _arabicIndex;

  SearchDuasUseCase(this._repo);

  /// Whether [query] is long enough to search on.
  bool canSearch(String query) => _clean(query).length >= minQueryLength;

  Future<ApiResult<DuaSearchResults>> call(String query) async {
    final cleaned = _clean(query);
    if (cleaned.length < minQueryLength) {
      return ApiResult.success(DuaSearchResults(query: cleaned, duas: const []));
    }
    if (!_arabicLetter.hasMatch(cleaned)) return _repo.searchDuas(cleaned);

    final index = await _loadArabicIndex();
    switch (index) {
      case ApiFailure(:final failure):
        return ApiResult.failure(failure);
      case ApiSuccess(data: final entries):
        final needle = ArabicTextFold.foldSpelling(cleaned);
        return ApiResult.success(
          DuaSearchResults(
            query: cleaned,
            duas: [
              for (final entry in entries)
                if (entry.folded.contains(needle)) entry.dua,
            ],
          ),
        );
    }
  }

  Future<ApiResult<List<({Dua dua, String folded})>>> _loadArabicIndex() async {
    final kept = _arabicIndex;
    if (kept != null) return ApiResult.success(kept);
    final result = await _repo.getAllDuas();
    switch (result) {
      case ApiFailure(:final failure):
        return ApiResult.failure(failure);
      case ApiSuccess(:final data):
        final index = [
          for (final dua in data.duas)
            (dua: dua, folded: ArabicTextFold.foldSpelling(dua.arabic)),
        ];
        _arabicIndex = index;
        return ApiResult.success(index);
    }
  }

  static String _clean(String query) {
    final trimmed = query.trim();
    return trimmed.length <= maxQueryLength
        ? trimmed
        : trimmed.substring(0, maxQueryLength).trimRight();
  }
}
