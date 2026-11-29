import 'hijri_date.dart';

/// The eight standard phases of the moon.
enum MoonPhase {
  newMoon,
  waxingCrescent,
  firstQuarter,
  waxingGibbous,
  fullMoon,
  waningGibbous,
  lastQuarter,
  waningCrescent,

  /// A phase name the app does not know.
  unknown,
}

/// How likely the new crescent is to be seen, as UmmahAPI grades it.
enum CrescentVisibility {
  notVisible,
  possiblyVisible,
  likelyVisible,
  clearlyVisible,
  fullMoon,
  waning,
  unknown,
}

/// The moon on one day (`/api/moon`).
class MoonSnapshot {
  /// Average days from one new moon to the next.
  static const double synodicMonthDays = 29.530588;

  /// The Gregorian day at UTC midnight.
  final DateTime gregorian;
  final HijriDate hijri;
  final bool isSacredMonth;

  /// What the month is known for, in English.
  final String? monthNote;

  /// Days since the last new moon.
  final double ageDays;
  final MoonPhase phase;

  /// The phase as UmmahAPI names it, for a phase the app does not know.
  final String phaseName;

  /// 0 to 100.
  final double illuminationPct;
  final CrescentVisibility crescentVisibility;

  /// In English.
  final String crescentNote;
  final DateTime? lastNewMoonAt;
  final DateTime? nextNewMoonAt;

  /// In English.
  final String disclaimer;

  const MoonSnapshot({
    required this.gregorian,
    required this.hijri,
    required this.ageDays,
    required this.phase,
    required this.phaseName,
    required this.illuminationPct,
    this.isSacredMonth = false,
    this.monthNote,
    this.crescentVisibility = CrescentVisibility.unknown,
    this.crescentNote = '',
    this.lastNewMoonAt,
    this.nextNewMoonAt,
    this.disclaimer = '',
  });

  /// The lit share of the disc, 0 to 1.
  double get illuminatedFraction => (illuminationPct / 100).clamp(0.0, 1.0);

  /// Whether the lit part is growing. At the new and the full moon, where
  /// the phase does not say, the moon's age decides.
  bool get isWaxing => switch (phase) {
    MoonPhase.waxingCrescent ||
    MoonPhase.firstQuarter ||
    MoonPhase.waxingGibbous => true,
    MoonPhase.waningGibbous ||
    MoonPhase.lastQuarter ||
    MoonPhase.waningCrescent => false,
    MoonPhase.newMoon ||
    MoonPhase.fullMoon ||
    MoonPhase.unknown => ageDays < synodicMonthDays / 2,
  };
}

/// An upcoming conjunction and the month its crescent opens
/// (`/api/moon/phases`).
class NewMoon {
  final int lunation;

  /// The conjunction, in UTC.
  final DateTime conjunctionUtc;

  /// The Hijri day the conjunction falls on.
  final HijriDate hijri;

  /// The day the crescent is expected, at UTC midnight; null when unknown.
  final DateTime? expectedCrescent;

  /// The number (1–12) of the Hijri month the crescent starts.
  final int startingMonth;

  /// That month as UmmahAPI spells it in English.
  final String startingMonthName;

  const NewMoon({
    required this.lunation,
    required this.conjunctionUtc,
    required this.hijri,
    required this.startingMonth,
    this.expectedCrescent,
    this.startingMonthName = '',
  });

  /// The Hijri year of the month the crescent starts: the next year when
  /// it starts Muharram after a conjunction in Dhu al-Hijjah.
  int get startingHijriYear =>
      startingMonth < hijri.month ? hijri.year + 1 : hijri.year;
}
