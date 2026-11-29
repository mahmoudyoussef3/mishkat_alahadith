/// One of the twelve months, with what it is known for
/// (`/api/islamic-months`).
class IslamicMonth {
  final int number;
  final String nameEnglish;
  final String nameArabic;

  /// In English.
  final String significance;

  const IslamicMonth({
    required this.number,
    required this.nameEnglish,
    required this.nameArabic,
    this.significance = '',
  });
}

/// A month of one Hijri year with its real length (`/api/moon/months`).
class HijriYearMonth {
  final int number;
  final String name;
  final String nameArabic;

  /// 29 or 30.
  final int days;
  final bool isSacred;

  /// In English; null when nothing is noted.
  final String? note;

  const HijriYearMonth({
    required this.number,
    required this.name,
    required this.nameArabic,
    required this.days,
    this.isSacred = false,
    this.note,
  });
}

/// The months of one Hijri year in the Umm al-Qura calendar.
class HijriYearCalendar {
  final int hijriYear;

  /// 354 or 355.
  final int totalDays;
  final List<HijriYearMonth> months;

  const HijriYearCalendar({
    required this.hijriYear,
    required this.totalDays,
    required this.months,
  });
}

/// A month of the year shown on the months screen: its length that year
/// with what it is known for.
class HijriMonthDetails {
  final int number;
  final String nameArabic;
  final String nameEnglish;
  final int days;
  final bool isSacred;

  /// In English; null when unknown.
  final String? significance;

  const HijriMonthDetails({
    required this.number,
    required this.nameArabic,
    required this.nameEnglish,
    required this.days,
    this.isSacred = false,
    this.significance,
  });
}

/// A Hijri year, month by month.
class HijriYearOverview {
  final int hijriYear;
  final int totalDays;
  final List<HijriMonthDetails> months;

  const HijriYearOverview({
    required this.hijriYear,
    required this.totalDays,
    required this.months,
  });
}
