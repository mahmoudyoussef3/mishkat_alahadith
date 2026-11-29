/// Who a name is given to. The API lists one name, «Salam», as [unisex];
/// its gender filter accepts only [male] and [female].
enum NameGender { male, female, unisex }

/// Another spelling of a name, pointing at its own entry.
class NameRef {
  final int id;

  /// The transliteration, e.g. «Nour».
  final String name;

  const NameRef({required this.id, required this.name});

  @override
  bool operator ==(Object other) =>
      other is NameRef && other.id == id && other.name == name;

  @override
  int get hashCode => Object.hash(id, name);
}

/// One of the 210 curated Islamic names.
class IslamicName {
  /// 1–210.
  final int id;

  /// The Latin transliteration, e.g. «Muhammad».
  final String name;

  /// The name in Arabic script with diacritics, e.g. «مُحَمَّد».
  final String arabic;
  final NameGender gender;

  /// In English, as the API gives it.
  final String meaning;

  /// One origin or several joined by «/», e.g. «Hebrew/Arabic».
  final String origin;

  /// The root letters separated by spaces («ح م د»); null for names of
  /// non-Arabic origin.
  final String? root;

  /// In English; null when the API has none.
  final String? note;

  /// The other spellings of this name.
  final List<NameRef> variants;

  /// The main entry this name is a spelling of.
  final NameRef? variantOf;

  const IslamicName({
    required this.id,
    required this.name,
    required this.arabic,
    required this.gender,
    required this.meaning,
    required this.origin,
    this.root,
    this.note,
    this.variants = const [],
    this.variantOf,
  });

  /// The root letters one by one: «ح م د» → [ح, م, د]; empty without a root.
  List<String> get rootLetters => [
    for (final letter in (root ?? '').split(RegExp(r'\s+')))
      if (letter.isNotEmpty) letter,
  ];

  /// The origins the name is made of: «Hebrew/Arabic» → [Hebrew, Arabic].
  List<String> get originParts => [
    for (final part in origin.split('/'))
      if (part.trim().isNotEmpty) part.trim(),
  ];

  @override
  bool operator ==(Object other) => other is IslamicName && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
