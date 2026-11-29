import '../../domain/entities/hadith_collection.dart';
import '../../domain/entities/hadith_collections_overview.dart';
import '../../domain/entities/hadith_page.dart';
import '../../domain/entities/hadith_search_result.dart';
import '../../domain/entities/ummah_hadith.dart';
import '../models/hadith_collection_model.dart';
import '../models/hadith_page_model.dart';
import '../models/hadith_search_model.dart';
import '../models/ummah_hadith_model.dart';

extension HadithCollectionModelMapper on HadithCollectionModel {
  HadithCollection toEntity() => HadithCollection(
    key: key,
    name: name,
    arabicName: arabicName,
    author: author,
    reliability: reliability,
    totalHadiths: totalHadiths,
  );
}

extension HadithCollectionsModelMapper on HadithCollectionsModel {
  HadithCollectionsOverview toEntity() => HadithCollectionsOverview(
    collections: [for (final c in collections) c.toEntity()],
    totalHadiths: totalHadiths,
    source: source,
  );
}

extension UmmahHadithModelMapper on UmmahHadithModel {
  UmmahHadith toEntity() => UmmahHadith(
    id: id,
    collection: collection,
    collectionName: collectionName,
    number: number,
    arabic: arabic,
    english: english,
    grade: grade,
  );
}

extension HadithPageModelMapper on HadithPageModel {
  HadithPage toEntity() => HadithPage(
    collection: collection,
    collectionName: collectionName,
    page: page,
    limit: limit,
    total: total,
    totalPages: totalPages,
    hadiths: [for (final h in hadiths) h.toEntity()],
  );
}

extension HadithSearchModelMapper on HadithSearchModel {
  HadithSearchResult toEntity() => HadithSearchResult(
    query: query,
    collection: collection,
    totalFound: totalFound,
    hadiths: [for (final h in hadiths) h.toEntity()],
  );
}
