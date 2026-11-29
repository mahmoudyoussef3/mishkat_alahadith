import '../../domain/entities/dua.dart';
import '../../domain/entities/dua_category.dart';
import '../../domain/entities/dua_category_duas.dart';
import '../../domain/entities/dua_collection.dart';
import '../../domain/entities/dua_detail.dart';
import '../../domain/entities/dua_search_results.dart';
import '../models/dua_category_duas_model.dart';
import '../models/dua_category_model.dart';
import '../models/dua_collection_model.dart';
import '../models/dua_detail_model.dart';
import '../models/dua_model.dart';
import '../models/dua_search_results_model.dart';

extension DuaModelMapper on DuaModel {
  Dua toEntity() => Dua(
    id: id,
    categoryId: category,
    title: title,
    arabic: arabic,
    transliteration: transliteration,
    translation: translation,
    source: source,
    repeat: repeat,
    reference: reference,
    authenticityNote: authenticityNote,
    sameAs: sameAs,
  );
}

extension DuaCategoryModelMapper on DuaCategoryModel {
  DuaCategory toEntity({int? count}) => DuaCategory(
    id: id,
    name: name,
    description: description,
    count: this.count ?? count,
  );
}

extension DuaCollectionModelMapper on DuaCollectionModel {
  DuaCollection toEntity() => DuaCollection(
    total: total,
    categories: [for (final category in categories) category.toEntity()],
    duas: [for (final dua in duas) dua.toEntity()],
  );
}

extension DuaDetailModelMapper on DuaDetailModel {
  DuaDetail toEntity() => DuaDetail(
    dua: dua.toEntity(),
    category: category.toEntity(),
    totalDuas: totalDuas,
  );
}

extension DuaCategoryDuasModelMapper on DuaCategoryDuasModel {
  DuaCategoryDuas toEntity() => DuaCategoryDuas(
    category: category.toEntity(count: total),
    total: total,
    duas: [for (final dua in duas) dua.toEntity()],
  );
}

extension DuaSearchResultsModelMapper on DuaSearchResultsModel {
  DuaSearchResults toEntity() => DuaSearchResults(
    query: query,
    duas: [for (final dua in results) dua.toEntity()],
  );
}
