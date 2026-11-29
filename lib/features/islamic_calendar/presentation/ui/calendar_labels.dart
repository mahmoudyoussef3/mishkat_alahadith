import 'package:mishkat_almasabih/core/helpers/arabic_digits.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_plurals.dart';
import 'package:mishkat_almasabih/core/helpers/arabic_time_format.dart';

import '../../domain/entities/hijri_date.dart';
import '../../domain/entities/moon.dart';

/// The Hijri months in Arabic, Muharram first.
const List<String> hijriMonthNamesArabic = [
  'محرم',
  'صفر',
  'ربيع الأول',
  'ربيع الآخر',
  'جمادى الأولى',
  'جمادى الآخرة',
  'رجب',
  'شعبان',
  'رمضان',
  'شوال',
  'ذو القعدة',
  'ذو الحجة',
];

/// The Gregorian months in Arabic, January first, for the date pickers.
const List<String> gregorianMonthNamesArabic = [
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
];

/// Hijri month [month] (1–12) in Arabic.
String hijriMonthArabic(int month) =>
    month >= 1 && month <= 12 ? hijriMonthNamesArabic[month - 1] : '';

/// [date] in Arabic: "١٨ جُمَادَىٰ الثَّانِيَة ١٤٤٨ هـ", in the service's
/// own spelling of the month when it gave one.
String formatHijriArabic(HijriDate date, {bool withEra = true}) {
  final month =
      date.monthNameArabic.isNotEmpty
          ? date.monthNameArabic
          : hijriMonthArabic(date.month);
  final era = withEra ? ' هـ' : '';
  return '${toArabicDigits('${date.day}')} $month '
      '${toArabicDigits('${date.year}')}$era';
}

/// A day of a Hijri month: "٢٧ رجب".
String formatHijriMonthDay(int month, int day) =>
    '${toArabicDigits('$day')} ${hijriMonthArabic(month)}';

/// A Gregorian day with its weekday: "السبت، ٢٨ نوفمبر ٢٠٢٦".
String formatGregorianArabic(DateTime date, {bool withWeekday = true}) {
  final day = formatArabicGregorianDate(date);
  return withWeekday ? '${arabicWeekday(date)}، $day' : day;
}

/// A UTC instant's clock time: "٠٠:٥١ بتوقيت غرينتش".
String formatUtcClock(DateTime instant) {
  final utc = instant.toUtc();
  final hour = utc.hour.toString().padLeft(2, '0');
  final minute = utc.minute.toString().padLeft(2, '0');
  return '${toArabicDigits('$hour:$minute')} بتوقيت غرينتش';
}

/// A decimal in Arabic digits with one place: 18.67 → "١٨٫٧", 100 → "١٠٠".
String formatArabicDecimal(double value) {
  final rounded = (value * 10).round() / 10;
  final text =
      rounded == rounded.roundToDouble()
          ? rounded.toInt().toString()
          : rounded.toStringAsFixed(1);
  return toArabicDigits(text).replaceAll('.', '٫');
}

/// An illumination percentage: "٨٤٫٧٪".
String formatPercent(double percent) => '${formatArabicDecimal(percent)}٪';

/// The phase in Arabic; null for a phase the app does not know.
String? arabicMoonPhase(MoonPhase phase) => switch (phase) {
  MoonPhase.newMoon => 'المحاق',
  MoonPhase.waxingCrescent => 'هلال متزايد',
  MoonPhase.firstQuarter => 'التربيع الأول',
  MoonPhase.waxingGibbous => 'أحدب متزايد',
  MoonPhase.fullMoon => 'البدر',
  MoonPhase.waningGibbous => 'أحدب متناقص',
  MoonPhase.lastQuarter => 'التربيع الأخير',
  MoonPhase.waningCrescent => 'هلال متناقص',
  MoonPhase.unknown => null,
};

/// The crescent grade in Arabic; null when unknown.
String? arabicCrescentVisibility(CrescentVisibility visibility) =>
    switch (visibility) {
      CrescentVisibility.notVisible => 'الهلال لا يُرى',
      CrescentVisibility.possiblyVisible => 'قد يُرى الهلال',
      CrescentVisibility.likelyVisible => 'يُرجَّح رؤية الهلال',
      CrescentVisibility.clearlyVisible => 'القمر ظاهر بوضوح',
      CrescentVisibility.fullMoon => 'القمر قرب البدر',
      CrescentVisibility.waning => 'القمر في تناقص',
      CrescentVisibility.unknown => null,
    };

/// The Arabic name of a well-known event UmmahAPI names in English; null
/// for one the app does not know, which is then shown as it came.
String? arabicEventName(String english) {
  final key = english.toLowerCase().replaceAll(RegExp('[^a-z]'), '');
  for (final (pattern, arabic) in _eventNames) {
    if (key.contains(pattern)) return arabic;
  }
  return null;
}

/// Matched in order, so the more specific patterns come first.
const List<(String, String)> _eventNames = [
  ('newyear', 'رأس السنة الهجرية'),
  ('ashura', 'يوم عاشوراء'),
  ('mawlid', 'المولد النبوي'),
  ('israandmiraj', 'الإسراء والمعراج'),
  ('israwalmiraj', 'الإسراء والمعراج'),
  ('miraj', 'الإسراء والمعراج'),
  ('midshaban', 'ليلة النصف من شعبان'),
  ('baraah', 'ليلة النصف من شعبان'),
  ('qadrwindow', 'بدء تحرّي ليلة القدر'),
  ('lastten', 'بدء العشر الأواخر'),
  ('laylatalqadr', 'ليلة القدر'),
  ('startoframadan', 'بداية شهر رمضان'),
  ('ramadanbegins', 'بداية شهر رمضان'),
  ('ramadanstart', 'بداية شهر رمضان'),
  ('firstoframadan', 'بداية شهر رمضان'),
  ('eidalfitr', 'عيد الفطر'),
  ('hajjbegins', 'بداية الحج (يوم التروية)'),
  ('startofhajj', 'بداية الحج (يوم التروية)'),
  ('tarwiyah', 'يوم التروية'),
  ('arafah', 'يوم عرفة'),
  ('arafat', 'يوم عرفة'),
  ('eidaladha', 'عيد الأضحى'),
];

/// How far off an event is: "اليوم", "غداً", "بعد يومين", "بعد ٣ أيام",
/// "بعد ٤٠ يوماً".
String formatDaysRemaining(int days) => switch (days) {
  <= 0 => 'اليوم',
  1 => 'غداً',
  _ => 'بعد ${arabicCount(days, dayNoun)}',
};

/// "يوم" after a number, in the genitive dual for use after "بعد".
const ArabicNoun dayNoun = ArabicNoun(
  singular: 'يوم',
  dual: 'يومين',
  plural: 'أيام',
  accusative: 'يوماً',
);

/// A length in days, nominative: "٢٩ يوماً", "٣٥٥ يوماً".
String formatDayCount(int days) => arabicCount(
  days,
  const ArabicNoun(
    singular: 'يوم',
    dual: 'يومان',
    plural: 'أيام',
    accusative: 'يوماً',
  ),
);

/// A countdown split for a badge: the number and the word under it
/// ("٥٨" / "يوماً"); today and tomorrow are words alone.
({String value, String unit}) countdownParts(int days) {
  if (days <= 0) return (value: 'اليوم', unit: '');
  if (days == 1) return (value: 'غداً', unit: '');
  final lastTwo = days % 100;
  final unit = switch (days) {
    2 => 'يومان',
    _ when lastTwo >= 3 && lastTwo <= 10 => 'أيام',
    _ when lastTwo >= 11 => 'يوماً',
    _ => 'يوم',
  };
  return (value: toArabicDigits('$days'), unit: unit);
}
