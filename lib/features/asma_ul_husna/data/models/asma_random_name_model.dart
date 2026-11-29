import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';

import 'asma_name_model.dart';

/// The `data` of `GET /api/asma-ul-husna/random`: the name, and a dhikr to
/// say with it as `context.dhikr_suggestion`.
class AsmaRandomNameModel {
  final AsmaNameModel name;
  final String? dhikrSuggestion;

  const AsmaRandomNameModel({required this.name, this.dhikrSuggestion});

  factory AsmaRandomNameModel.fromJson(Map<String, dynamic> json) {
    final suggestion =
        json.objectOrNull('context')?.stringOrNull('dhikr_suggestion')?.trim();
    return AsmaRandomNameModel(
      name: AsmaNameModel.fromJson(json.object('name')),
      dhikrSuggestion:
          suggestion == null || suggestion.isEmpty ? null : suggestion,
    );
  }
}
