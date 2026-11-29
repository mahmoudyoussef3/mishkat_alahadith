import 'ummah_hadith.dart';

/// One page of a collection's hadiths, in their order in the book.
final class HadithPage {
  final String collection;
  final String collectionName;

  /// From 1.
  final int page;
  final int limit;

  /// Hadiths in the whole collection; null when the service does not say.
  final int? total;
  final int totalPages;
  final List<UmmahHadith> hadiths;

  const HadithPage({
    required this.collection,
    required this.collectionName,
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
    required this.hadiths,
  });

  /// Whether a page follows this one. An empty page ends the collection
  /// whatever the count says.
  bool get hasMore => hadiths.isNotEmpty && page < totalPages;
}
