import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';

/// One of the names as UmmahAPI sends it.
class AsmaNameModel {
  final int number;
  final String arabic;
  final String transliteration;
  final String english;
  final String meaning;

  const AsmaNameModel({
    required this.number,
    required this.arabic,
    required this.transliteration,
    required this.english,
    required this.meaning,
  });

  /// Reads `number` and `arabic` strictly, the rest leniently.
  factory AsmaNameModel.fromJson(Map<String, dynamic> json) => AsmaNameModel(
    number: json.integer('number'),
    arabic: json.string('arabic').trim(),
    transliteration: json.stringOr('transliteration').trim(),
    english: json.stringOr('english').trim(),
    meaning: json.stringOr('meaning').trim(),
  );
}
