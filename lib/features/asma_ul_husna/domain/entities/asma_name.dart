/// One of the 99 Names of Allah.
class AsmaName {
  static const int first = 1;
  static const int last = 99;

  /// Its place in the list, 1 to 99.
  final int number;
  final String arabic;
  final String transliteration;

  /// Its English rendering, such as "The Most Merciful".
  final String english;

  /// Its meaning explained in English.
  final String meaning;

  const AsmaName({
    required this.number,
    required this.arabic,
    required this.transliteration,
    required this.english,
    required this.meaning,
  });

  /// Whether [number] is the place of one of the names.
  static bool isValidNumber(int number) => number >= first && number <= last;

  @override
  bool operator ==(Object other) =>
      other is AsmaName &&
      other.number == number &&
      other.arabic == arabic &&
      other.transliteration == transliteration &&
      other.english == english &&
      other.meaning == meaning;

  @override
  int get hashCode =>
      Object.hash(number, arabic, transliteration, english, meaning);
}
