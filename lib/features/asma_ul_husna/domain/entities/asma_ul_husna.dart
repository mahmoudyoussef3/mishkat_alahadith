import 'asma_name.dart';

/// The 99 Names with what is said about them.
class AsmaUlHusna {
  final List<AsmaName> names;
  final String arabicTitle;
  final String englishTitle;

  /// An English description of the names.
  final String description;

  /// The hadith on the reward of learning them, in English.
  final String hadith;

  const AsmaUlHusna({
    required this.names,
    required this.arabicTitle,
    required this.englishTitle,
    required this.description,
    required this.hadith,
  });
}
