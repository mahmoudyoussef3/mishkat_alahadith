/// Lenient readers for decoded JSON, shared by the UmmahAPI models.
///
/// The optional readers return null for a missing or mistyped value; the
/// required ones throw a [FormatException] naming the key, which the data
/// layer reports as an unreadable answer. Numbers sent as strings
/// (`"illumination_pct": "84.7"`) are read as numbers.
extension JsonRead on Map<String, dynamic> {
  String? stringOrNull(String key) => switch (this[key]) {
    final String value => value,
    final num value => '$value',
    _ => null,
  };

  String string(String key) => stringOrNull(key) ?? _missing(key);

  /// [key]'s text, or [fallback] when it has none.
  String stringOr(String key, [String fallback = '']) =>
      stringOrNull(key) ?? fallback;

  int? intOrNull(String key) => switch (this[key]) {
    final int value => value,
    final num value => value.toInt(),
    final String value => int.tryParse(value) ?? double.tryParse(value)?.toInt(),
    _ => null,
  };

  int integer(String key) => intOrNull(key) ?? _missing(key);

  double? doubleOrNull(String key) => switch (this[key]) {
    final num value => value.toDouble(),
    final String value => double.tryParse(value),
    _ => null,
  };

  double decimal(String key) => doubleOrNull(key) ?? _missing(key);

  bool flag(String key, {bool fallback = false}) => switch (this[key]) {
    final bool value => value,
    final String value => value == 'true',
    _ => fallback,
  };

  Map<String, dynamic>? objectOrNull(String key) => switch (this[key]) {
    final Map<String, dynamic> value => value,
    _ => null,
  };

  Map<String, dynamic> object(String key) => objectOrNull(key) ?? _missing(key);

  /// The maps in the list under [key]; anything else in it is skipped, and
  /// a missing list reads as empty.
  List<Map<String, dynamic>> objects(String key) => switch (this[key]) {
    final List<dynamic> list => [
      for (final item in list)
        if (item is Map<String, dynamic>) item,
    ],
    _ => const [],
  };

  /// The texts in the list under [key]; a missing list reads as empty.
  List<String> strings(String key) => switch (this[key]) {
    final List<dynamic> list => [
      for (final item in list)
        if (item is String) item,
    ],
    _ => const [],
  };

  /// The string values of the map under [key], e.g. a verse's translations
  /// by edition key.
  Map<String, String> stringMap(String key) => switch (this[key]) {
    final Map<String, dynamic> map => {
      for (final MapEntry(:key, :value) in map.entries)
        if (value is String) key: value,
    },
    _ => const {},
  };

  Never _missing(String key) =>
      throw FormatException('Missing or mistyped "$key"');
}
