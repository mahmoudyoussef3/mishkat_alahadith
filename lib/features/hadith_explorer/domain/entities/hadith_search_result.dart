import 'ummah_hadith.dart';

/// The hadiths whose English text matches a query.
final class HadithSearchResult {
  final String query;

  /// The collection searched; null for all of them.
  final String? collection;

  /// Matches found, at most the limit asked for.
  final int totalFound;
  final List<UmmahHadith> hadiths;

  const HadithSearchResult({
    required this.query,
    required this.collection,
    required this.totalFound,
    required this.hadiths,
  });

  /// No matches for [query].
  const HadithSearchResult.empty(this.query, {this.collection})
    : totalFound = 0,
      hadiths = const [];

  bool get isEmpty => hadiths.isEmpty;
}
