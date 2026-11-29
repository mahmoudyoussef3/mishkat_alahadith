import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';

/// A collection as `GET /api/hadith/collections` lists it.
class HadithCollectionModel {
  final String key;
  final String name;
  final String arabicName;
  final String author;
  final String reliability;

  /// Null when the answer does not say.
  final int? totalHadiths;

  const HadithCollectionModel({
    required this.key,
    required this.name,
    required this.arabicName,
    required this.author,
    required this.reliability,
    required this.totalHadiths,
  });

  factory HadithCollectionModel.fromJson(Map<String, dynamic> json) {
    final key = json.string('key');
    final name = json.stringOr('name', key);
    return HadithCollectionModel(
      key: key,
      name: name,
      arabicName: json.stringOr('arabic_name', name),
      author: json.stringOr('author'),
      reliability: json.stringOr('reliability'),
      totalHadiths: json.intOrNull('total_hadiths'),
    );
  }
}

/// The `data` of `GET /api/hadith/collections`.
class HadithCollectionsModel {
  final List<HadithCollectionModel> collections;
  final int totalHadiths;
  final String source;

  const HadithCollectionsModel({
    required this.collections,
    required this.totalHadiths,
    required this.source,
  });

  factory HadithCollectionsModel.fromJson(Map<String, dynamic> json) {
    final collections = [
      for (final item in json.objects('collections'))
        HadithCollectionModel.fromJson(item),
    ];
    return HadithCollectionsModel(
      collections: collections,
      totalHadiths:
          json.intOrNull('total_hadiths') ??
          collections.fold(0, (sum, c) => sum + (c.totalHadiths ?? 0)),
      source: json.stringOr('source'),
    );
  }
}
