import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';

import 'dua_category_model.dart';
import 'dua_model.dart';

/// The `data` of `GET /api/duas/{id}` and `GET /api/duas/random`: a dua's
/// fields with its `category_info` (and, for the random one, `total_duas`)
/// beside them.
class DuaDetailModel {
  final DuaModel dua;
  final DuaCategoryModel category;
  final int? totalDuas;

  const DuaDetailModel({
    required this.dua,
    required this.category,
    this.totalDuas,
  });

  factory DuaDetailModel.fromJson(Map<String, dynamic> json) {
    final dua = DuaModel.fromJson(json);
    return DuaDetailModel(
      dua: dua,
      category: DuaCategoryModel.fromJson(
        json.objectOrNull('category_info') ?? {'id': dua.category},
      ),
      totalDuas: json.intOrNull('total_duas'),
    );
  }
}
