/// A hadith from UmmahAPI, in Arabic with its English translation.
final class UmmahHadith {
  /// `bukhari-1`, `tirmidhi-2787.2`.
  final String id;

  /// The key of the collection it is in.
  final String collection;

  /// The collection's English name.
  final String collectionName;

  /// Its number within the collection; some are decimal (`2787.2`).
  final String number;

  /// Null when the source has no Arabic text for it.
  final String? arabic;

  /// Null when the source has no English text for it.
  final String? english;

  /// The grade as the source writes it (`Sahih`, `Daif Isnaad`), when given.
  final String? grade;

  const UmmahHadith({
    required this.id,
    required this.collection,
    required this.collectionName,
    required this.number,
    this.arabic,
    this.english,
    this.grade,
  });

  @override
  bool operator ==(Object other) =>
      other is UmmahHadith &&
      other.id == id &&
      other.collection == collection &&
      other.collectionName == collectionName &&
      other.number == number &&
      other.arabic == arabic &&
      other.english == english &&
      other.grade == grade;

  @override
  int get hashCode => Object.hash(
    id,
    collection,
    collectionName,
    number,
    arabic,
    english,
    grade,
  );
}
