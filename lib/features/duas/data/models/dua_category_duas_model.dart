import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';

import 'dua_category_model.dart';
import 'dua_model.dart';

/// The `data` of `GET /api/duas/category/{category}`.
class DuaCategoryDuasModel {
  final DuaCategoryModel category;
  final int total;
  final List<DuaModel> duas;

  const DuaCategoryDuasModel({
    required this.category,
    required this.total,
    required this.duas,
  });

  factory DuaCategoryDuasModel.fromJson(Map<String, dynamic> json) {
    final duas = json.objects('duas').map(DuaModel.fromJson).toList();
    return DuaCategoryDuasModel(
      category: DuaCategoryModel.fromJson(json.object('category')),
      total: json.intOrNull('total') ?? duas.length,
      duas: duas,
    );
  }
}
