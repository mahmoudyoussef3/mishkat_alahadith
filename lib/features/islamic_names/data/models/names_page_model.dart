import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';

import 'islamic_name_model.dart';

/// The `data` of `GET /api/names`.
class NamesPageModel {
  final int total;
  final int page;
  final int limit;
  final int totalPages;
  final List<IslamicNameModel> names;

  const NamesPageModel({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
    required this.names,
  });

  factory NamesPageModel.fromJson(Map<String, dynamic> json) {
    final names = [
      for (final name in json.objects('names')) IslamicNameModel.fromJson(name),
    ];
    return NamesPageModel(
      total: json.intOrNull('total') ?? names.length,
      page: json.intOrNull('page') ?? 1,
      limit: json.intOrNull('limit') ?? names.length,
      totalPages: json.intOrNull('total_pages') ?? 1,
      names: names,
    );
  }
}

/// The `data` of `GET /api/names/search`.
class NamesSearchModel {
  final String query;
  final int resultsCount;
  final List<IslamicNameModel> names;

  const NamesSearchModel({
    required this.query,
    required this.resultsCount,
    required this.names,
  });

  factory NamesSearchModel.fromJson(Map<String, dynamic> json) {
    final names = [
      for (final name in json.objects('names')) IslamicNameModel.fromJson(name),
    ];
    return NamesSearchModel(
      query: json.stringOr('query'),
      resultsCount: json.intOrNull('results_count') ?? names.length,
      names: names,
    );
  }
}
