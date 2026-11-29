import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';

import 'asma_name_model.dart';

/// The `data` of `GET /api/asma-ul-husna/search?q=`.
class AsmaSearchResultsModel {
  final String query;
  final List<AsmaNameModel> results;

  const AsmaSearchResultsModel({required this.query, required this.results});

  factory AsmaSearchResultsModel.fromJson(Map<String, dynamic> json) =>
      AsmaSearchResultsModel(
        query: json.stringOr('query'),
        results: json.objects('results').map(AsmaNameModel.fromJson).toList(),
      );
}
