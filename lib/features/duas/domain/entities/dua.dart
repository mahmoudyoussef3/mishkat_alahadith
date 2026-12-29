/// A supplication from the Quran or the Sunnah, with where it is reported.
///
/// Two duas are the same when they share an [id].
class Dua {
  final int id;

  /// The id of the category it is listed under, such as `morning`.
  final String categoryId;

  final String arabic;

  /// Where it is reported, such as "Sahih Muslim 4:2088".
  final String source;

  /// How many times it is said; at least 1.
  final int repeat;

  /// A hadith number to look it up by, such as "Sahih Muslim 2723".
  final String? reference;

  /// A word on its grading, when it is weak or not a hadith of the Prophet
  /// (peace be upon him).
  final String? authenticityNote;

  /// The id of the dua this one repeats, when it is listed twice.
  final int? sameAs;

  const Dua({
    required this.id,
    required this.categoryId,
    required this.arabic,
    required this.source,
    this.repeat = 1,
    this.reference,
    this.authenticityNote,
    this.sameAs,
  });

  /// Whether it is said more than once.
  bool get isRepeated => repeat > 1;

  @override
  bool operator ==(Object other) => other is Dua && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
