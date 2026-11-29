import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';

import 'dua_category_model.dart';
import 'dua_model.dart';

/// The `data` of `GET /api/duas`.
class DuaCollectionModel {
  final int total;
  final List<DuaCategoryModel> categories;
  final List<DuaModel> duas;

  const DuaCollectionModel({
    required this.total,
    required this.categories,
    required this.duas,
  });

  factory DuaCollectionModel.fromJson(Map<String, dynamic> json) {
    final duas = json.objects('duas').map(DuaModel.fromJson).toList();
    return DuaCollectionModel(
      total: json.intOrNull('total') ?? duas.length,
      categories:
          json.objects('categories').map(DuaCategoryModel.fromJson).toList(),
      duas: duas,
    );
  }
}
