import 'islamic_name.dart';

/// The origins the names list can be filtered by.
///
/// The API matches an origin filter anywhere in a name's origin, so
/// «Persian» also finds «Persian/Arabic»: the filters are the single
/// origins the compound ones are made of.
abstract final class NameOrigins {
  /// The origins of the 210 names as the API lists them, so every filter
  /// shows before the pages that hold them are loaded.
  static const List<String> known = [
    'Arabic',
    'Hebrew',
    'Persian',
    'Aramaic',
    'Urdu',
  ];

  /// [known] and [offered], followed by any other origin seen in [names],
  /// each once.
  static List<String> withSeen(
    Iterable<IslamicName> names, {
    Iterable<String> offered = const [],
  }) {
    final origins = <String>{...known, ...offered};
    for (final name in names) {
      origins.addAll(name.originParts);
    }
    return List.unmodifiable(origins);
  }
}
