import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';

/// A dua as UmmahAPI sends it.
class DuaModel {
  final int id;
  final String category;
  final String title;
  final String arabic;
  final String transliteration;
  final String translation;
  final String source;
  final int repeat;
  final String? reference;
  final String? authenticityNote;
  final int? sameAs;

  const DuaModel({
    required this.id,
    required this.category,
    required this.title,
    required this.arabic,
    required this.transliteration,
    required this.translation,
    required this.source,
    required this.repeat,
    this.reference,
    this.authenticityNote,
    this.sameAs,
  });

  /// Reads `id`, `category` and `arabic` strictly; the rest leniently, a
  /// blank optional text reading as none and a missing repeat as once.
  factory DuaModel.fromJson(Map<String, dynamic> json) {
    final repeat = json.intOrNull('repeat') ?? 1;
    return DuaModel(
      id: json.integer('id'),
      category: json.string('category'),
      title: json.stringOr('title').trim(),
      arabic: json.string('arabic').trim(),
      transliteration: json.stringOr('transliteration').trim(),
      translation: json.stringOr('translation').trim(),
      source: json.stringOr('source').trim(),
      repeat: repeat < 1 ? 1 : repeat,
      reference: _textOrNull(json, 'reference'),
      authenticityNote: _textOrNull(json, 'authenticity_note'),
      sameAs: json.intOrNull('same_as'),
    );
  }

  static String? _textOrNull(Map<String, dynamic> json, String key) {
    final text = json.stringOrNull(key)?.trim();
    return text == null || text.isEmpty ? null : text;
  }
}
