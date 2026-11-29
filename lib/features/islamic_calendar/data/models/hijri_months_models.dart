import 'package:mishkat_almasabih/core/networking/ummah_api/json_read.dart';

/// A month of `/api/islamic-months`.
class IslamicMonthModel {
  final int number;
  final String nameEnglish;
  final String nameArabic;
  final String significance;

  const IslamicMonthModel({
    required this.number,
    required this.nameEnglish,
    required this.nameArabic,
    this.significance = '',
  });

  factory IslamicMonthModel.fromJson(Map<String, dynamic> json) =>
      IslamicMonthModel(
        number: json.integer('number'),
        nameEnglish: json.string('name_english'),
        nameArabic: json.stringOr('name_arabic'),
        significance: json.stringOr('significance'),
      );
}

/// `/api/islamic-months`.
class IslamicMonthsModel {
  final List<IslamicMonthModel> months;

  const IslamicMonthsModel(this.months);

  factory IslamicMonthsModel.fromJson(Map<String, dynamic> json) =>
      IslamicMonthsModel([
        for (final month in json.objects('months'))
          IslamicMonthModel.fromJson(month),
      ]);
}

/// A month of `/api/moon/months`.
class HijriYearMonthModel {
  final int number;
  final String name;
  final String arabic;
  final int days;
  final bool sacred;
  final String? note;

  const HijriYearMonthModel({
    required this.number,
    required this.name,
    required this.arabic,
    required this.days,
    this.sacred = false,
    this.note,
  });

  factory HijriYearMonthModel.fromJson(Map<String, dynamic> json) {
    final days = json.integer('days');
    if (days < 29 || days > 30) {
      throw FormatException('A Hijri month of $days days');
    }
    return HijriYearMonthModel(
      number: json.integer('number'),
      name: json.stringOr('name'),
      arabic: json.stringOr('arabic'),
      days: days,
      sacred: json.flag('sacred'),
      note: json.stringOrNull('note'),
    );
  }
}

/// `/api/moon/months`.
class HijriYearCalendarModel {
  final int hijriYear;
  final int totalDays;
  final List<HijriYearMonthModel> months;

  const HijriYearCalendarModel({
    required this.hijriYear,
    required this.totalDays,
    required this.months,
  });

  factory HijriYearCalendarModel.fromJson(Map<String, dynamic> json) {
    final months = [
      for (final month in json.objects('months'))
        HijriYearMonthModel.fromJson(month),
    ];
    return HijriYearCalendarModel(
      hijriYear: json.integer('hijri_year'),
      totalDays:
          json.intOrNull('total_days') ??
          months.fold(0, (sum, month) => sum + month.days),
      months: months,
    );
  }
}
