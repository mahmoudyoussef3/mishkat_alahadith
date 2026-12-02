import 'package:mishkat_almasabih/core/domain/entities/explained_hadith.dart';

/// The hadith featured on one calendar day.
class DailyHadith {
  /// Local midnight of the day.
  final DateTime day;
  final ExplainedHadith hadith;

  const DailyHadith({required this.day, required this.hadith});
}

/// One day's "حديث اليوم" notification, and when it goes out.
typedef DailyHadithReminder = ({DateTime fireAt, DailyHadith dailyHadith});
