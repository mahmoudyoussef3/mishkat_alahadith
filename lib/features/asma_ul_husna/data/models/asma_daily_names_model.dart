import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';

import 'asma_name_model.dart';

/// The `data` of `GET /api/asma-ul-husna/daily/{day}`.
class AsmaDailyNamesModel {
  final int day;
  final List<AsmaNameModel> names;
  final String suggestion;

  const AsmaDailyNamesModel({
    required this.day,
    required this.names,
    required this.suggestion,
  });

  /// [day] stands in for a missing `day_number`.
  factory AsmaDailyNamesModel.fromJson(
    Map<String, dynamic> json, {
    required int day,
  }) => AsmaDailyNamesModel(
    day: json.intOrNull('day_number') ?? day,
    names: json.objects('names').map(AsmaNameModel.fromJson).toList(),
    suggestion: json.stringOr('suggestion').trim(),
  );
}
