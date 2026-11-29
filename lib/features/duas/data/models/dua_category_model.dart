import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';

/// A dua category as UmmahAPI sends it, in the categories list (with a
/// count) or as a dua's `category_info` (without one).
class DuaCategoryModel {
  final String id;
  final String name;
  final String description;
  final int? count;

  const DuaCategoryModel({
    required this.id,
    required this.name,
    required this.description,
    this.count,
  });

  factory DuaCategoryModel.fromJson(Map<String, dynamic> json) {
    final id = json.string('id');
    return DuaCategoryModel(
      id: id,
      name: json.stringOr('name', id),
      description: json.stringOr('description'),
      count: json.intOrNull('count'),
    );
  }
}
