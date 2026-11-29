import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';

import 'ummah_hadith_model.dart';

/// The `data` of `GET /api/hadith/search`.
class HadithSearchModel {
  final String query;
  final String? collection;
  final int totalFound;
  final List<UmmahHadithModel> hadiths;

  const HadithSearchModel({
    required this.query,
    required this.collection,
    required this.totalFound,
    required this.hadiths,
  });

  factory HadithSearchModel.fromJson(Map<String, dynamic> json) {
    final hadiths = [
      for (final item in json.objects('hadiths'))
        UmmahHadithModel.fromJson(item),
    ];
    return HadithSearchModel(
      query: json.stringOr('query'),
      collection: json.stringOrNull('collection'),
      totalFound: json.intOrNull('total_found') ?? hadiths.length,
      hadiths: hadiths,
    );
  }
}
