import '../../domain/entities/date_conversion.dart';
import '../../domain/entities/hijri_date.dart';
import '../../domain/entities/hijri_months.dart';
import '../../domain/entities/islamic_event.dart';
import '../../domain/entities/moon.dart';
import '../models/calendar_date_models.dart';
import '../models/hijri_months_models.dart';
import '../models/islamic_events_model.dart';
import '../models/moon_models.dart';

extension GregorianDayModelMapper on GregorianDayModel {
  DateTime toEntity() => DateTime.utc(year, month, day);
}

extension HijriDateModelMapper on HijriDateModel {
  HijriDate toEntity() => HijriDate(
    year: year,
    month: month,
    day: day,
    monthName: monthName,
    monthNameArabic: monthNameArabic,
    daysInMonth: daysInMonth,
    formatted: formatted,
  );
}

extension DateConversionModelMapper on DateConversionModel {
  DateConversion toEntity() =>
      DateConversion(gregorian: gregorian.toEntity(), hijri: hijri.toEntity());
}

extension AstronomicalConversionModelMapper on AstronomicalConversionModel {
  AstronomicalConversion toEntity() => AstronomicalConversion(
    gregorian: gregorian.toEntity(),
    hijri: hijri.toEntity(),
    isSacredMonth: hijri.isSacredMonth,
    monthNote: _nonEmpty(hijri.monthNote),
    note: _nonEmpty(note),
  );
}

extension IslamicMonthsModelMapper on IslamicMonthsModel {
  List<IslamicMonth> toEntity() => [
    for (final month in months)
      IslamicMonth(
        number: month.number,
        nameEnglish: month.nameEnglish,
        nameArabic: month.nameArabic,
        significance: month.significance,
      ),
  ];
}

extension HijriYearCalendarModelMapper on HijriYearCalendarModel {
  HijriYearCalendar toEntity() => HijriYearCalendar(
    hijriYear: hijriYear,
    totalDays: totalDays,
    months: [
      for (final month in months)
        HijriYearMonth(
          number: month.number,
          name: month.name,
          nameArabic: month.arabic,
          days: month.days,
          isSacred: month.sacred,
          note: _nonEmpty(month.note),
        ),
    ],
  );
}

extension IslamicEventModelMapper on IslamicEventModel {
  IslamicEvent toEntity() => IslamicEvent(
    month: month,
    day: day,
    name: name,
    description: description,
  );
}

extension IslamicEventsModelMapper on IslamicEventsModel {
  IslamicEventsCalendar toEntity() {
    final next = this.next;
    return IslamicEventsCalendar(
      today: today.toEntity(),
      next:
          next == null
              ? null
              : NextIslamicEvent(
                name: next.name,
                month: next.month,
                day: next.day,
              ),
      events: [for (final event in events) event.toEntity()],
      note: _nonEmpty(note),
    );
  }
}

extension MoonSnapshotModelMapper on MoonSnapshotModel {
  MoonSnapshot toEntity() => MoonSnapshot(
    gregorian: gregorian.toEntity(),
    hijri: hijri.toEntity(),
    isSacredMonth: hijri.isSacredMonth,
    monthNote: _nonEmpty(hijri.monthNote),
    ageDays: ageDays,
    phase: moonPhaseFromApi(phase),
    phaseName: phase,
    illuminationPct: illuminationPct.clamp(0.0, 100.0),
    crescentVisibility: crescentVisibilityFromApi(crescentVisibility),
    crescentNote: crescentNote,
    lastNewMoonAt: _instant(lastNewMoonUtc),
    nextNewMoonAt: _instant(nextNewMoonUtc),
    disclaimer: disclaimer,
  );
}

extension NewMoonsModelMapper on NewMoonsModel {
  /// The new moons whose date can be read, in the answer's order.
  List<NewMoon> toEntity() => [
    for (final newMoon in newMoons)
      if (newMoon.toEntity() case final NewMoon entity) entity,
  ];
}

extension NewMoonModelMapper on NewMoonModel {
  /// Null when the conjunction's date cannot be read.
  NewMoon? toEntity() {
    final day = _day(date);
    if (day == null) return null;
    final (hour, minute) = _clock(timeUtc);
    final starting = hijriMonthNumberFromApi(hijriMonthStarting);
    return NewMoon(
      lunation: lunation,
      conjunctionUtc: DateTime.utc(day.year, day.month, day.day, hour, minute),
      hijri: hijri.toEntity(),
      expectedCrescent: _day(expectedCrescentDate),
      // The crescent after a conjunction opens the month after the one
      // the conjunction falls in.
      startingMonth: starting ?? hijri.month % 12 + 1,
      startingMonthName: hijriMonthStarting,
    );
  }
}

/// The phase UmmahAPI names, read whatever its case and spacing.
MoonPhase moonPhaseFromApi(String name) => switch (_letters(name)) {
  'newmoon' => MoonPhase.newMoon,
  'waxingcrescent' => MoonPhase.waxingCrescent,
  'firstquarter' => MoonPhase.firstQuarter,
  'waxinggibbous' => MoonPhase.waxingGibbous,
  'fullmoon' => MoonPhase.fullMoon,
  'waninggibbous' => MoonPhase.waningGibbous,
  'lastquarter' || 'thirdquarter' => MoonPhase.lastQuarter,
  'waningcrescent' => MoonPhase.waningCrescent,
  _ => MoonPhase.unknown,
};

/// UmmahAPI's crescent grade (`possibly_visible` …).
CrescentVisibility crescentVisibilityFromApi(String grade) => switch (_letters(
  grade,
)) {
  'notvisible' => CrescentVisibility.notVisible,
  'possiblyvisible' => CrescentVisibility.possiblyVisible,
  'likelyvisible' => CrescentVisibility.likelyVisible,
  'clearlyvisible' => CrescentVisibility.clearlyVisible,
  'fullmoon' => CrescentVisibility.fullMoon,
  'waning' => CrescentVisibility.waning,
  _ => CrescentVisibility.unknown,
};

/// The number of the Hijri month UmmahAPI names, in any of the spellings
/// its services use ("Sha'ban", "Shaban", "Dhul Qadah", "Dhu al-Qi'dah");
/// null for a name it does not know.
int? hijriMonthNumberFromApi(String name) => _monthNumbers[_letters(name)];

const Map<String, int> _monthNumbers = {
  'muharram': 1,
  'safar': 2,
  'rabialawwal': 3,
  'rabiulawwal': 3,
  'rabialthani': 4,
  'rabiulthani': 4,
  'rabialakhir': 4,
  'rabiulakhir': 4,
  'jumadaalawwal': 5,
  'jumadialawwal': 5,
  'jumadaalula': 5,
  'jumadaalthani': 6,
  'jumadialthani': 6,
  'jumadaalakhirah': 6,
  'jumadialakhir': 6,
  'rajab': 7,
  'shaban': 8,
  'ramadan': 9,
  'ramadhan': 9,
  'shawwal': 10,
  'dhulqadah': 11,
  'dhulqidah': 11,
  'dhualqadah': 11,
  'dhualqidah': 11,
  'dhulhijjah': 12,
  'dhualhijjah': 12,
};

/// [text] lowercased, with everything but the letters a–z dropped.
String _letters(String text) =>
    text.toLowerCase().replaceAll(RegExp('[^a-z]'), '');

String? _nonEmpty(String? text) =>
    text == null || text.trim().isEmpty ? null : text;

/// A `YYYY-MM-DD` day at UTC midnight.
DateTime? _day(String? text) {
  final parsed = text == null ? null : DateTime.tryParse(text);
  return parsed == null
      ? null
      : DateTime.utc(parsed.year, parsed.month, parsed.day);
}

/// An ISO instant; a bare date is read as UTC midnight.
DateTime? _instant(String? text) {
  if (text == null) return null;
  final parsed = DateTime.tryParse(text);
  if (parsed == null) return null;
  return parsed.isUtc ? parsed : _day(text);
}

/// The hour and minute of `HH:MM`; midnight when unreadable.
(int, int) _clock(String text) {
  final parts = text.split(':');
  if (parts.length < 2) return (0, 0);
  final hour = int.tryParse(parts[0]);
  final minute = int.tryParse(parts[1]);
  if (hour == null || minute == null) return (0, 0);
  if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return (0, 0);
  return (hour, minute);
}
