/// Which collection to browse.
class HadithCollectionArgs {
  /// The collection's key (`bukhari`).
  final String key;

  /// Its English name.
  final String name;

  /// Its Arabic name.
  final String arabicName;

  /// Hadiths in it, when known.
  final int? totalHadiths;

  const HadithCollectionArgs({
    required this.key,
    required this.name,
    required this.arabicName,
    this.totalHadiths,
  });
}
