import 'asma_name.dart';

/// The names set for one day of the week, so all 99 are recited in a week.
class AsmaDailyNames {
  /// 1 for Monday through 7 for Sunday, as `DateTime.weekday`.
  final int day;
  final List<AsmaName> names;

  /// An English suggestion on reciting them.
  final String suggestion;

  const AsmaDailyNames({
    required this.day,
    required this.names,
    this.suggestion = '',
  });

  bool get isEmpty => names.isEmpty;
}
