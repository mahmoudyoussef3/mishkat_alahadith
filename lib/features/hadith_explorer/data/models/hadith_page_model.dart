import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';

import 'ummah_hadith_model.dart';

/// The `data` of `GET /api/hadith/{collection}?page=&limit=`.
class HadithPageModel {
  final String collection;
  final String collectionName;
  final int page;
  final int limit;

  /// Null when the answer does not say.
  final int? total;
  final int totalPages;
  final List<UmmahHadithModel> hadiths;

  const HadithPageModel({
    required this.collection,
    required this.collectionName,
    required this.page,
    required this.limit,
    required this.total,
    required this.totalPages,
    required this.hadiths,
  });

  /// [requestedPage] stands in for a missing `page`, so a page is never
  /// taken for an earlier one.
  factory HadithPageModel.fromJson(
    Map<String, dynamic> json, {
    int requestedPage = 1,
  }) {
    final collection = json.string('collection');
    final hadiths = [
      for (final item in json.objects('hadiths'))
        UmmahHadithModel.fromJson(item),
    ];
    final page = json.intOrNull('page') ?? requestedPage;
    final limit = json.intOrNull('limit') ?? hadiths.length;
    final total = json.intOrNull('total');
    return HadithPageModel(
      collection: collection,
      collectionName: json.stringOr('collection_name', collection),
      page: page,
      limit: limit,
      total: total,
      totalPages:
          json.intOrNull('total_pages') ??
          switch (total) {
            final total? when limit > 0 => (total / limit).ceil(),
            // Without a count, a full page is taken to have one after it.
            _ =>
              hadiths.isNotEmpty && hadiths.length >= limit ? page + 1 : page,
          },
      hadiths: hadiths,
    );
  }
}
