/// A hadith's number within its collection: a whole number (`7`) or, in
/// some collections, a decimal one for a further chain of the same hadith
/// (`2787.2`).
final class HadithNumber {
  /// The whole part: 2787 for both `2787` and `2787.2`.
  final int whole;

  /// The number as the service is asked for it, without leading zeros or
  /// trailing decimal zeros: `2787.2`, `7`.
  final String text;

  const HadithNumber._(this.whole, this.text);

  /// The number [whole]; null when it is below 1.
  static HadithNumber? ofWhole(int whole) =>
      whole < 1 ? null : HadithNumber._(whole, '$whole');

  static final RegExp _pattern = RegExp(r'^([0-9]{1,6})(?:\.([0-9]{1,3}))?$');

  /// [raw] read as a hadith number (Western digits); null when it is not
  /// one or is below 1.
  static HadithNumber? tryParse(String raw) {
    final match = _pattern.firstMatch(raw.trim());
    if (match == null) return null;
    final whole = int.parse(match.group(1)!);
    if (whole < 1) return null;
    final fraction = (match.group(2) ?? '').replaceFirst(RegExp(r'0+$'), '');
    return HadithNumber._(
      whole,
      fraction.isEmpty ? '$whole' : '$whole.$fraction',
    );
  }

  bool get isWhole => !text.contains('.');

  /// The whole number before this one: 6 before 7, and 2787 before
  /// `2787.2`. Null at the first hadith.
  int? get previous {
    final previous = isWhole ? whole - 1 : whole;
    return previous < 1 ? null : previous;
  }

  /// The whole number after this one: 2788 after both `2787` and `2787.2`.
  /// Null past [total], when the collection's size is known.
  int? nextWithin(int? total) {
    final next = whole + 1;
    return total != null && next > total ? null : next;
  }

  @override
  bool operator ==(Object other) => other is HadithNumber && other.text == text;

  @override
  int get hashCode => text.hashCode;

  @override
  String toString() => text;
}
