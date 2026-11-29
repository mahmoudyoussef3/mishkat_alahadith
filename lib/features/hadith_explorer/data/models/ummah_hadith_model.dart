import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';

/// A hadith as the hadith endpoints send it.
class UmmahHadithModel {
  final String id;
  final String collection;
  final String collectionName;
  final String number;
  final String? arabic;
  final String? english;
  final String? grade;

  const UmmahHadithModel({
    required this.id,
    required this.collection,
    required this.collectionName,
    required this.number,
    this.arabic,
    this.english,
    this.grade,
  });

  factory UmmahHadithModel.fromJson(Map<String, dynamic> json) {
    final collection = json.string('collection');
    final number = numberOf(json['hadithnumber']);
    return UmmahHadithModel(
      id: json.stringOr('id', '$collection-$number'),
      collection: collection,
      collectionName: json.stringOr('collection_name', collection),
      number: number,
      arabic: _textOf(json, 'arabic'),
      english: _textOf(json, 'english'),
      grade: _textOf(json, 'grade'),
    );
  }

  /// `hadithnumber` as text: `1` for 1 (or 1.0), `2787.2` for 2787.2.
  static String numberOf(Object? raw) => switch (raw) {
    final int value => '$value',
    final double value when value == value.truncateToDouble() =>
      '${value.toInt()}',
    final double value => '$value',
    final String value when value.trim().isNotEmpty => value.trim(),
    _ => throw const FormatException('Missing or mistyped "hadithnumber"'),
  };

  /// [key]'s text, null when missing or blank.
  static String? _textOf(Map<String, dynamic> json, String key) {
    final text = json.stringOrNull(key)?.trim();
    return text == null || text.isEmpty ? null : text;
  }
}
