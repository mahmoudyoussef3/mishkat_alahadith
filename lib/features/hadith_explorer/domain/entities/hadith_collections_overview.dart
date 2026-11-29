import 'hadith_collection.dart';

/// Every collection the service serves, with the hadiths they hold in all.
final class HadithCollectionsOverview {
  final List<HadithCollection> collections;

  /// Hadiths across every collection.
  final int totalHadiths;

  /// Where the service takes its texts from, as it names it.
  final String source;

  const HadithCollectionsOverview({
    required this.collections,
    required this.totalHadiths,
    required this.source,
  });

  /// The collection named [key], or null when the service lists none.
  HadithCollection? byKey(String key) {
    for (final collection in collections) {
      if (collection.key == key) return collection;
    }
    return null;
  }
}
