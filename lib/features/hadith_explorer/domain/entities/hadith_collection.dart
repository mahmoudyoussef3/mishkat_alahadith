/// One of the hadith books UmmahAPI serves, such as Sahih al-Bukhari.
final class HadithCollection {
  /// The key the service names it by (`bukhari`).
  final String key;

  /// Its English name (`Sahih al-Bukhari`).
  final String name;

  /// Its Arabic name (`صحيح البخاري`).
  final String arabicName;

  final String author;

  /// The service's overall grading of the book (`Sahih`, `Hasan/Sahih`,
  /// `Various`).
  final String reliability;

  /// Null when the service does not say.
  final int? totalHadiths;

  const HadithCollection({
    required this.key,
    required this.name,
    required this.arabicName,
    required this.author,
    required this.reliability,
    required this.totalHadiths,
  });

  @override
  bool operator ==(Object other) =>
      other is HadithCollection &&
      other.key == key &&
      other.name == name &&
      other.arabicName == arabicName &&
      other.author == author &&
      other.reliability == reliability &&
      other.totalHadiths == totalHadiths;

  @override
  int get hashCode =>
      Object.hash(key, name, arabicName, author, reliability, totalHadiths);
}
