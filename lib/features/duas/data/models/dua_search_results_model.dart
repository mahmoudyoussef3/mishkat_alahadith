import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';

import 'dua_model.dart';

/// The `data` of `GET /api/duas/search?q=`.
class DuaSearchResultsModel {
  final String query;
  final List<DuaModel> results;

  const DuaSearchResultsModel({required this.query, required this.results});

  factory DuaSearchResultsModel.fromJson(Map<String, dynamic> json) =>
      DuaSearchResultsModel(
        query: json.stringOr('query'),
        results: json.objects('results').map(DuaModel.fromJson).toList(),
      );
}
