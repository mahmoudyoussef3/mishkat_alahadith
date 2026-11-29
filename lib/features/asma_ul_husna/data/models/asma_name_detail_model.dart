import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';

import 'asma_name_model.dart';

/// The `data` of `GET /api/asma-ul-husna/{number}`: the name, and its
/// place as `context.position` ("1 of 99").
class AsmaNameDetailModel {
  static const int defaultTotal = 99;
  static final RegExp _ofTotal = RegExp(r'of\s+(\d+)');

  final AsmaNameModel name;
  final int total;

  const AsmaNameDetailModel({required this.name, required this.total});

  factory AsmaNameDetailModel.fromJson(Map<String, dynamic> json) {
    final position = json.objectOrNull('context')?.stringOrNull('position');
    final match = position == null ? null : _ofTotal.firstMatch(position);
    return AsmaNameDetailModel(
      name: AsmaNameModel.fromJson(json.object('name')),
      total: int.tryParse(match?.group(1) ?? '') ?? defaultTotal,
    );
  }
}
