/// Which hadith to open.
class HadithDetailArgs {
  /// The collection's key (`tirmidhi`).
  final String collection;

  /// The hadith's number in it (`7`, `2787.2`).
  final String number;

  /// The collection's size when known; stepping forward stops there.
  final int? totalHadiths;

  const HadithDetailArgs({
    required this.collection,
    required this.number,
    this.totalHadiths,
  });
}
