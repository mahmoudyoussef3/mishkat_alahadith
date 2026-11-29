import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';

/// A Gregorian day as the calendar and moon answers give it:
/// `{year, month, day, date, …}`.
class GregorianDayModel {
  final int year;
  final int month;
  final int day;

  const GregorianDayModel({
    required this.year,
    required this.month,
    required this.day,
  });

  factory GregorianDayModel.fromJson(Map<String, dynamic> json) {
    final year = json.integer('year');
    final month = json.integer('month');
    final day = json.integer('day');
    if (month < 1 || month > 12 || day < 1 || day > 31) {
      throw FormatException('Not a Gregorian day: $year-$month-$day');
    }
    return GregorianDayModel(year: year, month: month, day: day);
  }
}

/// A Hijri day. The calendar service and the moon service name a few
/// fields differently (`month_name_arabic` / `month_arabic`, `formatted` /
/// `date_formatted`); both are read.
class HijriDateModel {
  final int year;
  final int month;
  final int day;
  final String monthName;
  final String monthNameArabic;
  final int? daysInMonth;
  final String formatted;
  final bool isSacredMonth;
  final String? monthNote;

  const HijriDateModel({
    required this.year,
    required this.month,
    required this.day,
    this.monthName = '',
    this.monthNameArabic = '',
    this.daysInMonth,
    this.formatted = '',
    this.isSacredMonth = false,
    this.monthNote,
  });

  factory HijriDateModel.fromJson(Map<String, dynamic> json) {
    final year = json.integer('year');
    final month = json.integer('month');
    final day = json.integer('day');
    if (month < 1 || month > 12 || day < 1 || day > 30) {
      throw FormatException('Not a Hijri day: $year-$month-$day');
    }
    return HijriDateModel(
      year: year,
      month: month,
      day: day,
      monthName: json.stringOr('month_name'),
      monthNameArabic:
          json.stringOrNull('month_name_arabic') ??
          json.stringOr('month_arabic'),
      daysInMonth: json.intOrNull('days_in_month'),
      formatted:
          json.stringOrNull('formatted') ?? json.stringOr('date_formatted'),
      isSacredMonth: json.flag('is_sacred_month'),
      monthNote: json.stringOrNull('month_note'),
    );
  }
}

/// `/api/hijri-date`, `/api/gregorian-date` and `/api/today-hijri`.
class DateConversionModel {
  final GregorianDayModel gregorian;
  final HijriDateModel hijri;

  const DateConversionModel({required this.gregorian, required this.hijri});

  factory DateConversionModel.fromJson(Map<String, dynamic> json) =>
      DateConversionModel(
        gregorian: GregorianDayModel.fromJson(json.object('gregorian')),
        hijri: HijriDateModel.fromJson(json.object('hijri')),
      );
}

/// `/api/moon/hijri` and `/api/moon/gregorian`.
class AstronomicalConversionModel {
  final GregorianDayModel gregorian;
  final HijriDateModel hijri;
  final String? note;

  const AstronomicalConversionModel({
    required this.gregorian,
    required this.hijri,
    this.note,
  });

  factory AstronomicalConversionModel.fromJson(Map<String, dynamic> json) =>
      AstronomicalConversionModel(
        gregorian: GregorianDayModel.fromJson(json.object('gregorian')),
        hijri: HijriDateModel.fromJson(json.object('hijri')),
        note: json.stringOrNull('note'),
      );
}
