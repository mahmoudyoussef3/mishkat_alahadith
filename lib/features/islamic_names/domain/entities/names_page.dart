import 'islamic_name.dart';

/// One page of the names list.
class NamesPage {
  /// Names matching the filters across all pages.
  final int total;

  /// 1-based.
  final int page;
  final int limit;
  final int totalPages;
  final List<IslamicName> names;

  const NamesPage({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
    required this.names,
  });

  /// Whether a page follows this one.
  bool get hasMore => page < totalPages;
}

/// What a names search found.
class NamesSearchResult {
  /// Every name that matched, of which [names] holds the first ones.
  final int totalMatches;
  final List<IslamicName> names;

  const NamesSearchResult({required this.totalMatches, required this.names});

  static const empty = NamesSearchResult(totalMatches: 0, names: []);

  bool get isEmpty => names.isEmpty;
}
