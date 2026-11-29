import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';

/// A name as `/api/names` sends it.
class IslamicNameModel {
  final int id;
  final String name;
  final String arabic;

  /// `male`, `female` or `unisex`.
  final String gender;
  final String meaning;
  final String origin;
  final String? root;
  final String? note;
  final List<NameRefModel> variants;
  final NameRefModel? variantOf;

  const IslamicNameModel({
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

  factory IslamicNameModel.fromJson(Map<String, dynamic> json) {
    final variantOf = json.objectOrNull('variant_of');
    return IslamicNameModel(
      id: json.integer('id'),
      name: json.string('name'),
      arabic: json.string('arabic'),
      gender: json.stringOr('gender'),
      meaning: json.stringOr('meaning'),
      origin: json.stringOr('origin'),
      root: _textOrNull(json.stringOrNull('root')),
      note: _textOrNull(json.stringOrNull('note')),
      variants: [
        for (final variant in json.objects('variants'))
          NameRefModel.fromJson(variant),
      ],
      variantOf: variantOf == null ? null : NameRefModel.fromJson(variantOf),
    );
  }

  static String? _textOrNull(String? text) {
    final trimmed = text?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}

/// `{id, name}` of another spelling.
class NameRefModel {
  final int id;
  final String name;

  const NameRefModel({required this.id, required this.name});

  factory NameRefModel.fromJson(Map<String, dynamic> json) =>
      NameRefModel(id: json.integer('id'), name: json.string('name'));
}
