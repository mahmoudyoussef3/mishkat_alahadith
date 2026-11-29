import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';

import 'asma_name_model.dart';

/// The `data` of `GET /api/asma-ul-husna`.
class AsmaUlHusnaModel {
  final List<AsmaNameModel> names;
  final String arabicTitle;
  final String englishTitle;
  final String description;
  final String hadith;

  const AsmaUlHusnaModel({
    required this.names,
    required this.arabicTitle,
    required this.englishTitle,
    required this.description,
    required this.hadith,
  });

  factory AsmaUlHusnaModel.fromJson(Map<String, dynamic> json) =>
      AsmaUlHusnaModel(
        names: json.objects('names').map(AsmaNameModel.fromJson).toList(),
        arabicTitle: json.stringOr('arabic_title'),
        englishTitle: json.stringOr('english_title'),
        description: json.stringOr('description'),
        hadith: json.stringOr('hadith'),
      );
}
